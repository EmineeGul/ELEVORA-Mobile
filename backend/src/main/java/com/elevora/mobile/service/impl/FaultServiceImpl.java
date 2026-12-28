package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.FaultServiceDraft;
import com.elevora.mobile.dto.request.FaultServiceDraft.*;
import com.elevora.mobile.dto.response.FaultServiceOperation;
import com.elevora.mobile.dto.response.FaultServiceOperation.Readiness;
import com.elevora.mobile.dto.response.TaskDetail;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.dto.response.MaintenanceOperation.Category;
import com.elevora.mobile.dto.response.MaintenanceOperation.Item;
import com.elevora.mobile.repository.FaultServiceRepository;
import com.elevora.mobile.repository.FaultServiceRepository.Form;
import com.elevora.mobile.repository.MaintenanceRepository;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.repository.TaskRepository;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.FaultService;
import com.elevora.mobile.service.TaskService;
import com.elevora.mobile.validation.FaultServiceRules;
import java.time.Clock;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;
import java.util.stream.Stream;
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
@PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
public class FaultServiceImpl implements FaultService {
    private final FaultServiceRepository forms;
    private final MaintenanceRepository shared;
    private final TaskRepository tasks;
    private final TaskService taskService;
    private final TenantContext tenant;
    private final ObjectMapper json;
    private final Clock clock;

    private final java.util.Optional<CrmDraftSync> draftSync;

    public FaultServiceImpl(FaultServiceRepository forms, MaintenanceRepository shared, TaskRepository tasks,
                            TaskService taskService, TenantContext tenant, ObjectMapper json, Clock clock,
                            java.util.Optional<CrmDraftSync> draftSync) {
        this.draftSync = draftSync;
        this.forms = forms;
        this.shared = shared;
        this.tasks = tasks;
        this.taskService = taskService;
        this.tenant = tenant;
        this.json = json;
        this.clock = clock;
    }

    @Override
    @Transactional
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public FaultServiceOperation open(long taskId) {
        var scope = scope(taskId);
        var access = access(scope, true);
        if (forms.form(scope).isEmpty()) {
            if (!access.editable()) throw conflict();
            forms.create(scope);
        }
        return operation(scope, access, form(scope));
    }

    @Override
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public FaultServiceOperation read(long taskId) {
        var scope = scope(taskId);
        return operation(scope, access(scope, false), form(scope));
    }

    @Override
    @Transactional
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public FaultServiceOperation save(long taskId, FaultServiceDraft draft) {
        var scope = scope(taskId);
        var access = access(scope, true);
        var form = form(scope);
        if (!access.editable() || !form.editable() || draft.version() != form.version()) throw conflict();
        var items = items(shared.checklist(scope));
        var newChecks = validate(access, items, draft);
        var previous = checks(draft(form));
        var now = clock.instant();
        for (var old : previous.values()) {
            var replacement = newChecks.get(old.itemId());
            if (replacement == null || !FaultServiceRules.canReplace(old, replacement)) throw badRequest();
            if (!old.equals(replacement)) forms.recordCheckChange(scope, json.writeValueAsString(old), now);
        }
        if (!forms.save(scope, form, json.writeValueAsString(draft), now)) throw conflict();
        for (var check : newChecks.values()) {
            if (!check.equals(previous.get(check.itemId()))) {
                shared.saveAnswer(scope, check.itemId(), check.result().name(), check.explanation(),
                        json.writeValueAsString(check), now);
            }
        }
        var result = operation(scope, access, form(scope));
        if (tenant.identity().role() == MobileRole.FIELD_PERSONNEL) {
            draftSync.ifPresent(sync -> sync.capture(scope, form.id(), result));
        }
        return result;
    }

    @Override
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public Readiness readiness(long taskId) {
        var scope = scope(taskId);
        var access = access(scope, false);
        var form = form(scope);
        if (!access.editable() || !form.editable()) throw conflict();
        var draft = draft(form);
        return FaultServiceRules.evaluate(access.service(), items(shared.checklist(scope)), checks(draft), draft);
    }

    private Map<Long, Check> validate(Access access, List<Item> items, FaultServiceDraft draft) {
        if (Stream.of(draft.inspection(), draft.serviceEvaluation(), draft.component(), draft.faultCode(),
                draft.diagnosisNotes(), draft.interventionNotes(), draft.notes(), draft.resolution(),
                draft.followUpNotes()).anyMatch(FaultServiceImpl::invalidText)
                || draft.outcome() == Outcome.SERVICE_COMPLETED
                    && (!access.service() || !Boolean.FALSE.equals(draft.faultFound()))
                || access.service() && Boolean.FALSE.equals(draft.faultFound()) && draft.outcome() == Outcome.FIXED) {
            throw badRequest();
        }
        var byId = items.stream().collect(Collectors.toMap(Item::id, Function.identity()));
        var entered = new LinkedHashMap<Long, Check>();
        for (var check : draft.checks()) {
            var item = byId.get(check.itemId());
            if (item == null || entered.putIfAbsent(check.itemId(), check) != null || invalidText(check.explanation())
                    || invalidText(check.remediation())
                    || check.result() == Result.NOT_APPLICABLE && !item.allowsNotApplicable()) {
                throw badRequest();
            }
        }
        if (draft.recommendation() != null
                && !FaultServiceRules.recommendations(items, entered, draft).contains(draft.recommendation())) {
            throw badRequest();
        }
        return entered;
    }

    private FaultServiceOperation operation(Scope scope, Access access, Form form) {
        var categories = shared.checklist(scope);
        var draft = draft(form);
        return new FaultServiceOperation(access.task(), access.startedAt(), access.editable() && form.editable(),
                forms.report(scope), draft, form.version() == 0 ? null : form.savedAt(),
                categories, shared.photos(scope), shared.materials(scope),
                FaultServiceRules.evaluate(access.service(), items(categories), checks(draft), draft));
    }

    private FaultServiceDraft draft(Form form) {
        if (form.version() == 0) {
            Outcome outcome = switch (form.legacyOutcome() == null ? "" : form.legacyOutcome()) {
                case "COZULDU" -> Outcome.FIXED;
                case "COZULEMEDI", "PARCA_BEKLIYOR" -> Outcome.UNRESOLVED;
                default -> null;
            };
            return new FaultServiceDraft(0L, List.of(), java.util.Set.of(), null, null, null, null, null, null,
                    null, null, null, null, form.legacyDiagnosis(), form.legacyIntervention(), null,
                    outcome, form.legacyResolution(), null, null, null, null, null, null);
        }
        var saved = json.readValue(form.draft(), FaultServiceDraft.class);
        return new FaultServiceDraft(form.version(), saved.checks(), saved.operations(), saved.initialState(),
                saved.entrapment(), saved.inspection(), saved.faultFound(), saved.serviceEvaluation(), saved.category(),
                saved.component(), saved.faultCode(), saved.diagnosis(), saved.severity(), saved.diagnosisNotes(),
                saved.interventionNotes(), saved.notes(), saved.outcome(), saved.resolution(), saved.recommendation(),
                saved.followUp(), saved.followUpReason(), saved.followUpNotes(), saved.followUpPriority(), saved.followUpDate());
    }

    private Scope scope(long taskId) {
        var identity = tenant.identity();
        return new Scope(identity.organizationId(), identity.userId(), taskId);
    }

    private Access access(Scope scope, boolean lock) {
        if (lock && !tasks.lockAssignedTask(scope.organization(), scope.person(), scope.task())) throw notFound();
        var row = tasks.detail(scope.organization(), scope.person(), scope.task()).orElseThrow(FaultServiceImpl::notFound);
        var type = row.task().type();
        if (!"ariza".equals(type) && !"kontrol".equals(type)) throw notFound();
        var detail = tenant.identity().role() == MobileRole.COMPANY_ADMIN
                ? taskService.assignedFaultDetail(scope.task()) : taskService.detail(scope.task());
        boolean active = detail.action() == TaskDetail.Action.CONTINUE || detail.action() == TaskDetail.Action.CONTINUE_INTERVENTION;
        return new Access(detail, row.startedAt(), "kontrol".equals(type),
                row.startedAt() != null && active && "CALISILIYOR".equals(row.workStatus()));
    }

    private Form form(Scope scope) {
        return forms.form(scope).orElseThrow(FaultServiceImpl::notFound);
    }

    private static Map<Long, Check> checks(FaultServiceDraft draft) {
        return draft.checks().stream().collect(Collectors.toMap(Check::itemId, Function.identity()));
    }

    private static List<Item> items(List<Category> categories) {
        return categories.stream().flatMap(category -> category.items().stream()).toList();
    }

    private static boolean invalidText(String value) {
        return value != null && value.indexOf(0) >= 0;
    }

    private static ResponseStatusException badRequest() { return new ResponseStatusException(HttpStatus.BAD_REQUEST); }
    private static ResponseStatusException conflict() { return new ResponseStatusException(HttpStatus.CONFLICT); }
    private static ResponseStatusException notFound() { return new ResponseStatusException(HttpStatus.NOT_FOUND); }

    private record Access(TaskDetail task, Instant startedAt, boolean service, boolean editable) {}
}
