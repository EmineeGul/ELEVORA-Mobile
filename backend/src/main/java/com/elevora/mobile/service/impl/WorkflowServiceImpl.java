package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.response.Approval;
import com.elevora.mobile.dto.response.TaskDetail;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.repository.TaskRepository;
import com.elevora.mobile.repository.WorkflowRepository;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.*;
import java.time.*;
import java.util.List;
import java.util.Set;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.ObjectMapper;

@Service
@Profile("!bootstrap")
@Transactional
public class WorkflowServiceImpl implements WorkflowService {
    private final TenantContext tenant;
    private final TaskRepository tasks;
    private final WorkflowRepository workflow;
    private final TaskService details;
    private final ObjectMapper json;
    private final Clock clock;
    private final ReportService reports;
    private final java.util.Optional<CrmWorkSync> workSync;

    public WorkflowServiceImpl(TenantContext tenant, TaskRepository tasks, WorkflowRepository workflow,
            TaskService details, ObjectMapper json, Clock clock, ReportService reports, DeliveryService deliveries,
            java.util.Optional<CrmWorkSync> workSync) {
        this.workSync = workSync;
        this.deliveries = deliveries;
        this.reports = reports;
        this.tenant = tenant;
        this.tasks = tasks;
        this.workflow = workflow;
        this.details = details;
        this.json = json;
        this.clock = clock;
    }

    private final DeliveryService deliveries;

    @Override
    @PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
    public java.util.Map<String, Boolean> categories() {
        var user = tenant.identity();
        return workflow.categories(user.organizationId(), user.userId());
    }

    @Override
    @PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
    public void saveCategory(String category, boolean enabled) {
        var user = tenant.identity();
        workflow.saveCategory(user.organizationId(), user.userId(), category, enabled);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean approvalNotifications() {
        var identity = tenant.identity();
        return workflow.approvalNotifications(identity.organizationId(), identity.userId());
    }

    @Override
    public void saveApprovalNotifications(boolean enabled) {
        var identity = tenant.identity();
        workflow.saveApprovalNotifications(identity.organizationId(), identity.userId(), enabled);
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public TaskDetail transition(long id, Action action, com.elevora.mobile.dto.request.Submission request) {
        var user = tenant.identity();
        var s = new Scope(user.organizationId(), user.userId(), id);
        if (!tasks.lockAssignedTask(s.organization(), s.person(), id)) throw missing();
        var row = tasks.detail(s.organization(), s.person(), id).orElseThrow(WorkflowServiceImpl::missing);
        if ("iptal_edildi".equals(row.task().status())) throw conflict();
        boolean admin = user.role() == MobileRole.COMPANY_ADMIN;
        boolean upkeep = "bakim".equals(row.task().type());
        if (upkeep ? admin : !Set.of("ariza","kontrol").contains(row.task().type())) throw missing();
        var now = clock.instant().atOffset(ZoneOffset.UTC);
        var timer = WorkTimer.at(row, now.toInstant());
        String before = row.task().status();
        String after = before;
        String event;
        switch (action) {
            case PAUSE -> {
                if (!timer.running()) throw conflict();
                workflow.time(s, timer.milliseconds(), null, now);
                event = "ARA_VERILDI";
            }
            case RESUME -> {
                if (!timer.paused()) throw conflict();
                workflow.time(s, timer.milliseconds(), now, now);
                event = "GOREVE_DEVAM_EDILDI";
            }
            case SUBMIT -> {
                Long version = request.version();
                if (!timer.running() || version == null || version < 0) throw conflict();
                String snapshot = reports.snapshot(id, request, timer.milliseconds());
                snapshot = deliveries.bind(id, request, snapshot);
                var form = workflow.freeze(s, upkeep, true, version);
                if (form == null || !workflow.submit(s, upkeep, form, snapshot, now)) throw conflict();
                after = "onay_bekliyor";
                workflow.time(s, timer.milliseconds(), null, now);
                workflow.state(s, after, "DONDURULDU", now);
                event = "ONAYA_GONDERILDI";
                if (admin || workSync.isEmpty())
                    workflow.notifyUsers(s, null, "ONAY_BEKLIYOR", "Yönetici Onayı Bekleniyor");
            }
            case REVISE -> {
                if (!"duzeltme_bekliyor".equals(before) || !("YEREL_IADE".equals(row.task().approval())
                        || "CRM_IADE".equals(row.task().approval()))
                        || !"DONDURULDU".equals(row.workStatus())
                        || workflow.freeze(s, upkeep, false, -1) == null) throw conflict();
                after = "devam_ediyor";
                workflow.state(s, after, "CALISILIYOR", now);
                workflow.time(s, timer.milliseconds(), now, now);
                event = "REVIZYON_BASLATILDI";
            }
            default -> throw conflict();
        }
        workflow.history(s, event, before, after, null, now);
        if (!admin && workSync.isPresent()) {
            if (row.acceptedAt() == null || row.assignmentVersion() == null) throw conflict();
            if (action == Action.SUBMIT && !workflow.bindCrmSubmission(s)) throw conflict();
            workSync.orElseThrow().capture(s.organization(), s.person(), id, event);
        }
        return admin ? details.assignedFaultDetail(id) : details.detail(id);
    }


    @Override
    @PreAuthorize("hasRole('COMPANY_ADMIN')")
    @Transactional(readOnly = true)
    public List<Approval> pending() {
        var user = tenant.identity();
        return workflow.pending(user.organizationId(), user.userId(), null).stream()
                .map(p -> new Approval(p.id(), p.task(), p.sender(), p.submitted().toInstant(), json.readTree(p.content())))
                .toList();
    }

    @Override
    @PreAuthorize("hasRole('COMPANY_ADMIN')")
    public void decide(long approval, String revision) {
        if (revision != null && revision.isBlank()) throw invalid();
        var user = tenant.identity();
        var p = workflow.pending(user.organizationId(), user.userId(), approval).stream()
                .findFirst().orElseThrow(WorkflowServiceImpl::missing);
        var s = new Scope(user.organizationId(), user.userId(), p.task());
        var now = clock.instant().atOffset(ZoneOffset.UTC);
        boolean approved = revision == null;
        String status = approved ? "tamamlandi" : "duzeltme_bekliyor";
        if (!workflow.decide(s, approval, approved ? "YEREL_ONAY" : "YEREL_IADE", revision, now)) throw conflict();
        workflow.state(s, status, "DONDURULDU", now);
        workflow.history(s, approved ? "GOREV_ONAYLANDI" : "DUZELTME_ISTENDI", "onay_bekliyor", status, revision, now);
        workflow.notifyUsers(s, p.sender(), approved ? "ONAY_SONUCU" : "DUZELTME",
                approved ? "Görev onaylandı" : "Düzeltme istendi");
    }

    private static ResponseStatusException missing() { return new ResponseStatusException(HttpStatus.NOT_FOUND); }
    private static ResponseStatusException conflict() { return new ResponseStatusException(HttpStatus.CONFLICT); }
    private static ResponseStatusException invalid() { return new ResponseStatusException(HttpStatus.valueOf(422)); }
}
