package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.TaskQuery;
import com.elevora.mobile.dto.response.TaskPage;
import com.elevora.mobile.dto.response.TaskDetail;
import com.elevora.mobile.mapper.TaskMapper;
import com.elevora.mobile.repository.DashboardRepository;
import com.elevora.mobile.repository.TaskRepository;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.TaskService;
import java.time.Clock;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.TemporalAdjusters;
import java.util.List;
import java.util.Set;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
@Profile("!bootstrap")
public class TaskServiceImpl implements TaskService {
    private static final int HISTORY_SIZE = 20;
    private static final Set<String> NO_OVERDUE_BADGE =
            Set.of("tamamlandi", "kapatildi", "iptal_edildi", "onay_bekliyor");
    private final TaskRepository tasks;
    private final DashboardRepository dashboard;
    private final TenantContext tenant;
    private final TaskMapper mapper;
    private final Clock clock;

    public TaskServiceImpl(TaskRepository tasks, DashboardRepository dashboard, TenantContext tenant,
                           TaskMapper mapper, Clock clock) {
        this.tasks = tasks;
        this.dashboard = dashboard;
        this.tenant = tenant;
        this.mapper = mapper;
        this.clock = clock;
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public TaskPage list(TaskQuery query) {
        return list(query, false);
    }

    @Override
    @PreAuthorize("hasRole('COMPANY_ADMIN')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public TaskPage assignedFaultOperations(int page) {
        return list(new TaskQuery(null, null, null, null, null, null, null, null, null, null, null, page, 20), true);
    }

    private TaskPage list(TaskQuery query, boolean faultOperationsOnly) {
        int page = query.page() == null ? 0 : query.page();
        int size = query.size() == null ? 20 : query.size();
        var search = validateSearch(query.search());
        if (page < 0 || size < 1 || size > 100
                || query.customerId() != null && query.customerId() <= 0
                || query.type() != null && !TaskQuery.TYPES.contains(query.type())
                || query.priority() != null && !TaskQuery.PRIORITIES.contains(query.priority())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
        var identity = tenant.identity();
        var zone = ZoneId.of(dashboard.zone(identity.organizationId()));
        var now = clock.instant();
        var today = now.atZone(zone).toLocalDate();
        var dates = dates(query, today);
        var result = tasks.list(new TaskRepository.Criteria(identity.organizationId(), identity.userId(), search, query,
                dates == null ? null : dates.from().atStartOfDay(zone).toInstant(),
                dates == null ? null : dates.until().atStartOfDay(zone).toInstant(), page, size, faultOperationsOnly));
        long pages = result.total() / size + (result.total() % size == 0 ? 0 : 1);
        return new TaskPage(result.records().stream().map(row -> mapper.toTask(row, zone, overdue(row, now))).toList(),
                result.total(), page, size, pages, page + 1L < pages, result.counts(),
                dashboard.unread(identity.organizationId(), identity.userId()), today);
    }

    static boolean overdue(TaskRepository.Row row, Instant now) {
        return row.deadline() != null && row.deadline().isBefore(now)
                && row.completedAt() == null && !NO_OVERDUE_BADGE.contains(row.status());
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public List<Long> customers(String search) {
        var identity = tenant.identity();
        return tasks.customers(identity.organizationId(), identity.userId(), validateSearch(search));
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public TaskDetail detail(long taskId) {
        var identity = tenant.identity();
        return detail(identity.organizationId(), identity.userId(), taskId);
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional
    public TaskDetail start(long taskId) {
        return start(taskId, false);
    }

    @Override
    @PreAuthorize("hasRole('COMPANY_ADMIN')")
    @Transactional
    public TaskDetail startAssignedFault(long taskId) {
        return start(taskId, true);
    }

    private TaskDetail start(long taskId, boolean faultOperationsOnly) {
        var identity = tenant.identity();
        long organization = identity.organizationId();
        long person = identity.userId();
        if (!tasks.lockAssignedTask(organization, person, taskId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
        var row = requireDetail(organization, person, taskId);
        if (faultOperationsOnly) requireFault(row);
        if (action(row) != TaskDetail.Action.START ||
                !tasks.recordStart(organization, person, taskId, row.task().status(), clock.instant())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT);
        }
        return detail(organization, person, taskId);
    }

    @Override
    @PreAuthorize("hasRole('COMPANY_ADMIN')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public TaskDetail assignedFaultDetail(long taskId) {
        var identity = tenant.identity();
        var row = requireDetail(identity.organizationId(), identity.userId(), taskId);
        requireFault(row);
        return detail(identity.organizationId(), identity.userId(), row);
    }

    private TaskDetail detail(long organization, long person, long taskId) {
        return detail(organization, person, requireDetail(organization, person, taskId));
    }

    private TaskDetail detail(long organization, long person, TaskRepository.DetailRow row) {
        long taskId = row.task().id();
        var zone = ZoneId.of(dashboard.zone(organization));
        var task = row.task();
        return new TaskDetail(mapper.toTask(task, zone, overdue(task, clock.instant())), row.technician(),
                mapper.planning(row, zone), row.correction(), tasks.checklistTitles(organization, taskId),
                tasks.photos(organization, person, taskId).stream().map(mapper::photo).toList(),
                history(organization, taskId, 0, zone), action(row), dashboard.unread(organization, person), WorkTimer.at(row, clock.instant()));
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public TaskDetail.HistoryPage history(long taskId, int page) {
        if (page < 0) throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        var identity = tenant.identity();
        requireDetail(identity.organizationId(), identity.userId(), taskId);
        return history(identity.organizationId(), taskId, page, ZoneId.of(dashboard.zone(identity.organizationId())));
    }

    @Override
    @PreAuthorize("hasRole('COMPANY_ADMIN')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public TaskDetail.HistoryPage assignedFaultHistory(long taskId, int page) {
        if (page < 0) throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        var identity = tenant.identity();
        requireFault(requireDetail(identity.organizationId(), identity.userId(), taskId));
        return history(identity.organizationId(), taskId, page, ZoneId.of(dashboard.zone(identity.organizationId())));
    }

    private TaskDetail.HistoryPage history(long organization, long taskId, int page, ZoneId zone) {
        var rows = tasks.history(organization, taskId, (long) page * HISTORY_SIZE, HISTORY_SIZE + 1);
        return new TaskDetail.HistoryPage(rows.stream().limit(HISTORY_SIZE).map(row -> mapper.history(row, zone)).toList(),
                page, rows.size() > HISTORY_SIZE);
    }

    private TaskRepository.DetailRow requireDetail(long organization, long person, long taskId) {
        return tasks.detail(organization, person, taskId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
    }

    private static void requireFault(TaskRepository.DetailRow row) {
        if (!"ariza".equals(row.task().type()) && !"kontrol".equals(row.task().type())) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
    }

    private static TaskDetail.Action action(TaskRepository.DetailRow row) {
        return switch (row.task().status()) {
            case "atandi" -> "TASLAK".equals(row.workStatus()) && row.startedAt() == null
                    ? TaskDetail.Action.START : TaskDetail.Action.NONE;
            case "devam_ediyor" -> TaskDetail.Action.CONTINUE;
            case "sorun_devam_ediyor" -> TaskDetail.Action.CONTINUE_INTERVENTION;
            case "onay_bekliyor" -> TaskDetail.Action.REPORT;
            case "duzeltme_bekliyor" -> TaskDetail.Action.CORRECT;
            case "tamamlandi" -> TaskDetail.Action.COMPLETED;
            case "kapatildi" -> TaskDetail.Action.RECORDS;
            default -> TaskDetail.Action.NONE;
        };
    }

    private static String validateSearch(String input) {
        var search = input == null ? "" : input.strip();
        if (search.length() > 240 || search.indexOf(0) >= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
        return search;
    }

    private static Dates dates(TaskQuery query, LocalDate today) {
        var from = query.dateFrom();
        var to = query.dateTo();
        if (from != null || to != null) {
            if (query.range() != null || from == null || to == null || to.isBefore(from)
                    || from.getYear() < 1 || to.getYear() > 9999) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
            }
            return new Dates(from, to.plusDays(1));
        }
        if (query.range() == null) {
            return null;
        }
        return switch (query.range()) {
            case today -> new Dates(today, today.plusDays(1));
            case week -> {
                var monday = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
                yield new Dates(monday, monday.plusWeeks(1));
            }
            case month -> {
                var first = today.withDayOfMonth(1);
                yield new Dates(first, first.plusMonths(1));
            }
        };
    }

    private record Dates(LocalDate from, LocalDate until) {}
}
