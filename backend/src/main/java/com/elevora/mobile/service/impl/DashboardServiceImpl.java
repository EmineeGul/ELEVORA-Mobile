package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.response.DashboardSummary;
import com.elevora.mobile.mapper.DashboardMapper;
import com.elevora.mobile.repository.DashboardRepository;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.DashboardService;
import java.time.Clock;
import java.time.DayOfWeek;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.temporal.TemporalAdjusters;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("!bootstrap")
public class DashboardServiceImpl implements DashboardService {
    private final DashboardRepository repository;
    private final DashboardMapper mapper;
    private final TenantContext tenant;
    private final Clock clock;
    @org.springframework.beans.factory.annotation.Autowired(required = false)
    private com.elevora.mobile.service.CrmTaskAssetService assets;

    private com.elevora.mobile.service.CrmTaskAssetService.Labels labels(
            java.util.stream.Stream<? extends DashboardRepository.TaskRow> rows) {
        return assets == null ? new com.elevora.mobile.service.CrmTaskAssetService.Labels(java.util.Map.of())
                : assets.labels(rows.map(DashboardRepository.TaskRow::getCrmTaskId).toList());
    }

    public DashboardServiceImpl(DashboardRepository repository, DashboardMapper mapper, TenantContext tenant, Clock clock) {
        this.repository = repository;
        this.mapper = mapper;
        this.tenant = tenant;
        this.clock = clock;
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public List<DashboardSummary.CalendarItem> calendarItems() {
        var identity = tenant.identity();
        var zone = ZoneId.of(repository.zone(identity.organizationId()));
        var now = clock.instant();
        var until = now.atZone(zone).plusDays(7).toInstant();
        var today = now.atZone(zone).toLocalDate();
        var monday = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        var items = repository.calendarItems(identity.organizationId(), identity.userId(), now, until,
                        today.atStartOfDay(zone).toInstant(), today.plusDays(1).atStartOfDay(zone).toInstant(),
                        monday.atStartOfDay(zone).toInstant(), monday.plusWeeks(1).atStartOfDay(zone).toInstant());
        var labels = labels(items.stream());
        return items.stream().map(row -> new DashboardSummary.CalendarItem(row.getId(), row.getNumber(), row.getType(),
                        row.getStatus(), row.getPriority(), row.getCustomerId(), row.getElevatorId(),
                        row.getScheduled() == null ? null : LocalDateTime.ofInstant(row.getScheduled(), zone),
                        row.getUpcoming(), row.getUrgent(),
                        row.getOverdue() ? Duration.between(row.getDeadline(), now).getSeconds() : null,
                        row.getToday(), row.getThisWeek(), row.getTitle(),
                        labels.forTask(row.getCrmTaskId(), row.getCustomerId(), row.getElevatorId())))
                .toList();
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public DashboardSummary.CalendarStats calendarStats() {
        var identity = tenant.identity();
        var zone = ZoneId.of(repository.zone(identity.organizationId()));
        var now = clock.instant().atZone(zone);
        var today = now.toLocalDate();
        var monday = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        var counts = repository.calendarCounts(identity.organizationId(), identity.userId(),
                today.atStartOfDay(zone).toInstant(), today.plusDays(1).atStartOfDay(zone).toInstant(),
                monday.atStartOfDay(zone).toInstant(), monday.plusWeeks(1).atStartOfDay(zone).toInstant(),
                now.toInstant(), now.plusDays(7).toInstant());
        return new DashboardSummary.CalendarStats(counts.getToday(), counts.getThisWeek(),
                counts.getUpcomingMaintenance(), counts.getOverdue());
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional
    public DashboardSummary summary() {
        var identity = tenant.identity();
        var organization = identity.organizationId();
        var person = identity.userId();
        var zone = ZoneId.of(repository.zone(organization));
        var now = clock.instant();
        var date = now.atZone(zone).toLocalDate();
        var start = date.atStartOfDay(zone).toInstant();
        var end = date.plusDays(1).atStartOfDay(zone).toInstant();
        repository.remind(organization, person, end, date.plusDays(2).atStartOfDay(zone).toInstant(),
                date.plusDays(1).toString());
        var counts = repository.daily(organization, person, start, end);
        var urgent = repository.urgent(organization, person);
        var today = repository.today(organization, person, start, end);
        var maintenance = repository.maintenance(organization, person, now);
        var labels = labels(java.util.stream.Stream.of(urgent, today, maintenance).flatMap(List::stream));
        return new DashboardSummary(date, counts.getTotal(), counts.getPending(), counts.getInProgress(),
                counts.getCompleted(), repository.unread(organization, person), repository.urgentCount(organization, person),
                urgent.stream().map(row -> mapper.task(row, zone, labels)).toList(),
                today.stream().map(row -> mapper.task(row, zone, labels)).toList(),
                maintenance.stream().map(row -> mapper.task(row, zone, labels)).toList(),
                repository.latestUnread(organization, person));
    }
}
