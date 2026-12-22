package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.MaintenanceDraft;
import com.elevora.mobile.dto.request.MaintenanceDraft.*;
import com.elevora.mobile.dto.response.MaintenanceOperation;
import com.elevora.mobile.dto.response.MaintenanceOperation.*;
import com.elevora.mobile.dto.response.TaskDetail;
import com.elevora.mobile.repository.MaintenanceRepository;
import com.elevora.mobile.repository.MaintenanceRepository.Form;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.repository.TaskRepository;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.MaintenanceService;
import com.elevora.mobile.service.TaskService;
import com.elevora.mobile.validation.MaintenanceRules;
import java.time.Clock;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.ObjectMapper;

@Service
@Profile("!bootstrap")
@PreAuthorize("hasRole('FIELD_PERSONNEL')")
public class MaintenanceServiceImpl implements MaintenanceService {
    private final MaintenanceRepository maintenance;
    private final TaskRepository tasks;
    private final TaskService taskService;
    private final TenantContext tenant;
    private final ObjectMapper json;
    private final Clock clock;

    private final java.util.Optional<CrmDraftSync> draftSync;

    public MaintenanceServiceImpl(MaintenanceRepository maintenance, TaskRepository tasks, TaskService taskService,
                                  TenantContext tenant, ObjectMapper json, Clock clock,
                                  java.util.Optional<CrmDraftSync> draftSync) {
        this.draftSync = draftSync;
        this.maintenance = maintenance;
        this.tasks = tasks;
        this.taskService = taskService;
        this.tenant = tenant;
        this.json = json;
        this.clock = clock;
    }

    @Override
    @Transactional
    public MaintenanceOperation open(long taskId) {
        var scope = scope(taskId);
        lock(scope);
        var task = task(scope);
        var form = maintenance.form(scope);
        if (form.isEmpty()) {
            if (!task.editable()) throw new ResponseStatusException(HttpStatus.CONFLICT);
            maintenance.create(scope);
        }
        return operation(scope, task, requireForm(scope));
    }

    @Override
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public MaintenanceOperation read(long taskId) {
        var scope = scope(taskId);
        return operation(scope, task(scope), requireForm(scope));
    }

    @Override
    @Transactional
    public MaintenanceOperation save(long taskId, MaintenanceDraft draft) {
        var scope = scope(taskId);
        lock(scope);
        var task = task(scope);
        var form = requireForm(scope);
        if (!task.editable() || !form.draft() || draft.version() != form.version()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT);
        }
        if (invalidText(draft.notes()) || invalidText(draft.otherOperations()) || invalidText(draft.followUpNotes())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
        var categories = maintenance.checklist(scope);
        var items = items(categories).stream().collect(Collectors.toMap(Item::id, Function.identity()));
        var updated = new LinkedHashMap<Long, Answer>();
        for (var answer : draft.answers()) {
            var item = items.get(answer.itemId());
            if (item == null || invalidText(answer.explanation()) || invalidText(answer.resolution())
                    || updated.putIfAbsent(answer.itemId(), answer) != null
                    || answer.result() == Result.NOT_APPLICABLE && !item.allowsNotApplicable()) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
            }
        }
        if (draft.assessment() != null && !MaintenanceRules.allowedAssessments(updated.values()).contains(draft.assessment())) {
            throw new ResponseStatusException(HttpStatus.UNPROCESSABLE_CONTENT);
        }
        var previous = draft(scope, form, true);
        var now = clock.instant();
        for (var old : previous.answers()) {
            var replacement = updated.get(old.itemId());
            if (!items.containsKey(old.itemId())) continue;
            if (replacement == null || !canReplace(old, replacement)) {
                throw new ResponseStatusException(HttpStatus.UNPROCESSABLE_CONTENT);
            }
            if (old.result() == Result.NONCONFORMING && !old.equals(replacement)) {
                maintenance.recordIssue(scope, json.writeValueAsString(old), now);
            }
        }
        var saved = new MaintenanceDraft(form.version() + 1, List.copyOf(updated.values()), draft.operations(),
                draft.otherOperations(), draft.notes(), draft.assessment(), draft.followUp(),
                draft.followUpNotes(), draft.followUpPriority(), draft.followUpDate());
        if (!maintenance.save(scope, form, json.writeValueAsString(saved), now)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT);
        }
        var oldAnswers = answerMap(previous);
        for (var answer : saved.answers()) {
            if (!answer.equals(oldAnswers.get(answer.itemId()))) {
                maintenance.saveAnswer(scope, answer.itemId(), answer.result().name(), answer.explanation(),
                        json.writeValueAsString(answer), now);
            }
        }
        var result = operation(scope, task, requireForm(scope));
        draftSync.ifPresent(sync -> sync.capture(scope, form.id(), result));
        return result;
    }

    private static boolean invalidText(String value) {
        return value != null && value.indexOf(0) >= 0;
    }

    private static boolean canReplace(Answer old, Answer next) {
        if (old.result() != Result.NONCONFORMING || MaintenanceRules.resolved(old)) return true;
        if (next.result() != Result.NONCONFORMING) return false;
        if (old.severity() == Severity.CRITICAL && next.severity() != Severity.CRITICAL) return false;
        return !Boolean.TRUE.equals(old.blocksSafeUse()) || Boolean.TRUE.equals(next.blocksSafeUse())
                || MaintenanceRules.resolved(next);
    }

    @Override
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public Readiness readiness(long taskId) {
        var scope = scope(taskId);
        var task = task(scope);
        var form = requireForm(scope);
        if (!task.editable() || !form.draft()) throw new ResponseStatusException(HttpStatus.CONFLICT);
        var draft = draft(scope, form, true);
        return MaintenanceRules.readiness(items(maintenance.checklist(scope)), answerMap(draft), draft);
    }

    private MaintenanceOperation operation(Scope scope, TaskAccess task, Form form) {
        var categories = maintenance.checklist(scope);
        var items = items(categories);
        var draft = draft(scope, form, task.editable());
        var answers = answerMap(draft);
        long suitable = 0, nonconforming = 0, notApplicable = 0;
        var issues = new java.util.ArrayList<Issue>();
        for (var item : items) {
            var answer = answers.get(item.id());
            if (!MaintenanceRules.counted(item, answer)) continue;
            switch (answer.result()) {
                case SUITABLE -> suitable++;
                case NONCONFORMING -> {
                    nonconforming++;
                    issues.add(new Issue(item.title(), answer));
                }
                case NOT_APPLICABLE -> notApplicable++;
            }
        }
        long answered = suitable + nonconforming + notApplicable;
        var progress = new Progress(suitable, nonconforming, notApplicable, items.size() - answered,
                items.isEmpty() ? 0 : (int) Math.round(100.0 * answered / items.size()));
        return new MaintenanceOperation(task.detail(), task.startedAt(), task.editable() && form.draft(),
                draft, form.version() == 0 ? null : form.savedAt(), categories, progress, issues,
                maintenance.photos(scope), maintenance.materials(scope), MaintenanceRules.readiness(items, answers, draft));
    }

    private MaintenanceDraft draft(Scope scope, Form form, boolean editable) {
        if (form.version() > 0) return json.readValue(form.data(), MaintenanceDraft.class);
        var answers = editable ? maintenance.legacyAnswers(scope).stream()
                .map(MaintenanceServiceImpl::legacyAnswer).filter(java.util.Objects::nonNull).toList()
                : List.<Answer>of();
        return new MaintenanceDraft(form.version(), answers, Set.of(), null, null, null, false, null, null, null);
    }

    private static Answer legacyAnswer(MaintenanceRepository.LegacyAnswer row) {
        var result = switch (row.value()) {
            case "true", "SUITABLE", "UYGUN" -> Result.SUITABLE;
            case "false", "NONCONFORMING", "UYGUNSUZ" -> Result.NONCONFORMING;
            case "NOT_APPLICABLE", "UYGULANAMAZ" -> Result.NOT_APPLICABLE;
            default -> null;
        };
        return result == null ? null : new Answer(row.itemId(), result, row.explanation(), null, null, null, null, false);
    }

    private static Map<Long, Answer> answerMap(MaintenanceDraft draft) {
        return draft.answers().stream().collect(Collectors.toMap(Answer::itemId, Function.identity()));
    }

    private static List<Item> items(List<Category> categories) {
        return categories.stream().flatMap(category -> category.items().stream()).toList();
    }

    private Scope scope(long taskId) {
        var identity = tenant.identity();
        return new Scope(identity.organizationId(), identity.userId(), taskId);
    }

    private void lock(Scope scope) {
        if (!tasks.lockAssignedTask(scope.organization(), scope.person(), scope.task())) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
    }

    private Form requireForm(Scope scope) {
        return maintenance.form(scope).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
    }

    private TaskAccess task(Scope scope) {
        var row = tasks.detail(scope.organization(), scope.person(), scope.task())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        if (!"bakim".equals(row.task().type())) throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        var detail = taskService.detail(scope.task());
        return new TaskAccess(detail, row.startedAt(), row.startedAt() != null
                && detail.action() == TaskDetail.Action.CONTINUE && "CALISILIYOR".equals(row.workStatus()));
    }

    private record TaskAccess(TaskDetail detail, java.time.Instant startedAt, boolean editable) {}
}
