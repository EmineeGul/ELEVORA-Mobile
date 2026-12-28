package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.CrmAssignmentReference;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.repository.CrmAssignmentRepository;
import com.elevora.mobile.service.CrmAssignmentService;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class CrmAssignmentServiceImpl implements CrmAssignmentService {
    private final RestCrmAuthenticationClient client;
    private final CrmIdentityMappingService mapping;
    private final CrmAssignmentRepository tasks;
    private final com.elevora.mobile.security.TenantContext tenant;

    public CrmAssignmentServiceImpl(RestCrmAuthenticationClient client, CrmIdentityMappingService mapping,
                                    CrmAssignmentRepository tasks, com.elevora.mobile.security.TenantContext tenant) {
        this.tenant = tenant;
        this.client = client;
        this.mapping = mapping;
        this.tasks = tasks;
    }

    @Override
    @Transactional
    public void receive(CrmAssignmentReference ref) {
        if (ref.crmOrganizationId() <= 0 || ref.crmUserId() <= 0 || ref.crmTaskId() <= 0) {
            throw AuthFailure.forbidden();
        }
        // Serialize before reading CRM, including when the first delivery races a reassignment.
        tasks.lock(ref.crmTaskId());
        var task = client.assignment(ref);
        if (task.crmOrganizationId() != ref.crmOrganizationId() || task.crmUserId() != ref.crmUserId()
                || task.crmTaskId() != ref.crmTaskId() || task.version() < 0) {
            throw AuthFailure.forbidden();
        }
        if (ref.editVersion() != null && (ref.cancellationVersion() != null || task.cancelled()
                || !task.mobile() || ref.editVersion() != task.version() || ref.linksChanged() == null)) {
            throw AuthFailure.forbidden();
        }
        if (ref.cancellationVersion() != null || task.cancelled()) {
            if (!task.cancelled() || !task.mobile() || !Long.valueOf(task.version()).equals(ref.cancellationVersion())
                    || task.assignmentId() == null || task.assignmentId() <= 0 || !tasks.cancel(task)) {
                throw AuthFailure.forbidden();
            }
            return;
        }
        if (!task.mobile()) {
            tasks.removeAssignee(task);
            return;
        }
        if (!task.fieldEligible()) throw AuthFailure.forbidden();
        if (task.assignmentId() == null || task.assignmentId() <= 0) throw AuthFailure.unavailable();
        var crm = client.currentAccess(ref.crmOrganizationId(), ref.crmUserId());
        if (!Long.valueOf(ref.crmOrganizationId()).equals(crm.crmOrganizationId())
                || !Long.valueOf(ref.crmUserId()).equals(crm.crmUserId())) {
            throw AuthFailure.forbidden();
        }
        var identity = mapping.mapAssignment(crm);
        var zone = ZoneId.of(crm.timeZone());
        if (ref.editVersion() != null) {
            if (!tasks.edit(identity.organization().id(), identity.user().id(), task,
                    atZone(task.scheduled(), zone), atZone(task.deadline(), zone), ref.linksChanged())) {
                throw AuthFailure.forbidden();
            }
            return;
        }
        if (!tasks.assign(identity.organization().id(), identity.user().id(), task,
                atZone(task.scheduled(), zone), atZone(task.deadline(), zone))) {
            throw AuthFailure.forbidden();
        }
        if ("bakim".equals(task.type()) && task.checks() != null && !task.checks().isEmpty()) {
            var ids = new java.util.HashSet<Long>();
            int position = 0;
            for (var check : task.checks()) {
                if (check == null || check.id() <= 0 || !ids.add(check.id()) || check.position() != ++position
                        || check.title() == null || check.title().isBlank() || check.title().length() > 250) {
                    throw AuthFailure.unavailable();
                }
            }
            tasks.appendMaintenanceChecks(identity.organization().id(), identity.user().id(), task);
        }
    }

    @Override
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public void verifyOwner(long taskId) {
        var user = tenant.identity();
        var owner = tasks.owner(user.organizationId(), user.userId(), taskId, false)
                .orElseThrow(AuthFailure::forbidden);
        var task = client.assignment(new CrmAssignmentReference(owner.crmOrganizationId(), owner.crmTaskId(),
                owner.crmUserId()));
        if (task.cancelled() || !task.mobile() || !task.fieldEligible()
                || task.crmOrganizationId() != owner.crmOrganizationId()
                || task.crmUserId() != owner.crmUserId() || task.crmTaskId() != owner.crmTaskId()
                || (owner.assignmentId() == null ? task.version() != owner.version()
                    : !owner.assignmentId().equals(task.assignmentId()))) throw AuthFailure.forbidden();
    }

    @Override
    @Transactional
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public void accept(long taskId, long version) {
        var user = tenant.identity();
        var owner = tasks.owner(user.organizationId(), user.userId(), taskId, true)
                .orElseThrow(AuthFailure::forbidden);
        if (version != owner.version() || (!owner.ready() && owner.acceptedAt() == null)) {
            throw new org.springframework.web.server.ResponseStatusException(org.springframework.http.HttpStatus.CONFLICT);
        }
        if (owner.acceptedAt() != null) {
            verifyOwner(taskId);
            return;
        }
        var result = client.accept(owner);
        if (result.crmOrganizationId() != owner.crmOrganizationId() || result.crmUserId() != owner.crmUserId()
                || result.crmTaskId() != owner.crmTaskId() || result.assignmentId() <= 0 || result.acceptedAt() == null
                || (owner.assignmentId() != null && owner.assignmentId() != result.assignmentId())
                || !tasks.recordAcceptance(user.organizationId(), user.userId(), taskId,
                        result.assignmentId(), result.acceptedAt())) throw AuthFailure.unavailable();
    }

    private OffsetDateTime atZone(LocalDateTime value, ZoneId zone) {
        return value == null ? null : value.atZone(zone).toOffsetDateTime();
    }
}
