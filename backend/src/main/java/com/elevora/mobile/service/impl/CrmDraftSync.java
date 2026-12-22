package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.CrmDraftEvent;
import com.elevora.mobile.dto.request.FaultServiceDraft;
import com.elevora.mobile.dto.request.MaintenanceDraft;
import com.elevora.mobile.dto.response.FaultServiceOperation;
import com.elevora.mobile.dto.response.MaintenanceOperation;
import com.elevora.mobile.dto.response.MaintenanceOperation.Category;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.repository.CrmAssignmentRepository;
import com.elevora.mobile.repository.CrmWorkRepository;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

@Service
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class CrmDraftSync {
    private static final Logger LOG = LoggerFactory.getLogger(CrmDraftSync.class);
    private final CrmAssignmentRepository assignments;
    private final CrmWorkRepository audit;
    private final ApplicationEventPublisher events;
    private final RestCrmAuthenticationClient client;

    public CrmDraftSync(CrmAssignmentRepository assignments, CrmWorkRepository audit,
                        ApplicationEventPublisher events, RestCrmAuthenticationClient client) {
        this.assignments = assignments;
        this.audit = audit;
        this.events = events;
        this.client = client;
    }

    record Pending(long org, UUID key, String reference, CrmDraftEvent event) {}

    public void capture(Scope scope, long formId, MaintenanceOperation saved) {
        var progress = saved.progress();
        capture(scope, formId, saved.task().task().type(), saved.draft().version(), saved.savedAt(),
                saved.categories(), progress.suitable() + progress.nonconforming() + progress.notApplicable(),
                saved.draft(), null);
    }

    public void capture(Scope scope, long formId, FaultServiceOperation saved) {
        capture(scope, formId, saved.task().task().type(), saved.draft().version(), saved.savedAt(),
                saved.categories(), saved.readiness().recordedChecks(), null, saved.draft());
    }

    private void capture(Scope scope, long formId, String type, long version, Instant savedAt,
                         List<Category> categories, long answered, MaintenanceDraft maintenance,
                         FaultServiceDraft fault) {
        var key = UUID.randomUUID();
        String reference = "Mobil görev #" + scope.task() + ", form #" + formId + ", sürüm " + version;
        var owner = assignments.owner(scope.organization(), scope.person(), scope.task(), false).orElse(null);
        long total = categories.stream().mapToLong(category -> category.items().size()).sum();
        var event = owner == null || owner.assignmentId() == null || owner.acceptedAt() == null ? null :
                new CrmDraftEvent(owner.crmOrganizationId(), owner.crmTaskId(), owner.crmUserId(),
                        owner.assignmentId(), owner.sessionVersion(), type, formId, version, savedAt, answered,
                        total, categories, maintenance, fault);
        audit.pending(scope.organization(), key, "GOREV_TASLAK", reference);
        events.publishEvent(new Pending(scope.organization(), key, reference, event));
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void send(Pending pending) {
        long start = System.nanoTime();
        String error = null;
        try {
            if (pending.event() == null) error = "CRM_ASSIGNMENT_MISSING";
            else client.sendDraft(pending.event());
        } catch (RuntimeException ex) {
            error = ex instanceof AuthFailure auth ? "CRM_" + auth.status().value() : "CRM_DRAFT_DELIVERY_FAILED";
        }
        if (error != null) LOG.error("CRM draft sync failed org={} key={} code={}",pending.org(),pending.key(),error);
        try {
            audit.finish(pending.org(), pending.key(), "CRM taslak aktarımı doğrulanamadı. " + pending.reference(),
                    error, (System.nanoTime()-start)/1_000_000);
        } catch (RuntimeException ex) {
            LOG.error("CRM draft audit failed org={} key={}",pending.org(),pending.key());
        }
    }
}
