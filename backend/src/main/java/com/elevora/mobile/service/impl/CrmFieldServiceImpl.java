package com.elevora.mobile.service.impl;

import com.elevora.mobile.config.AttachmentLimits;
import com.elevora.mobile.dto.request.CrmFieldQuery;
import com.elevora.mobile.dto.request.CrmReview;
import com.elevora.mobile.repository.ApprovalHistoryRepository;
import com.elevora.mobile.repository.WorkflowRepository;
import com.elevora.mobile.repository.CrmWorkRepository;
import java.time.Clock;
import java.time.ZoneOffset;
import java.nio.file.Path;
import org.springframework.beans.factory.annotation.Value;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import tools.jackson.databind.node.ObjectNode;
import com.elevora.mobile.dto.response.CrmFieldRecords;
import com.elevora.mobile.repository.AttachmentRepository;
import com.elevora.mobile.repository.CrmAssignmentRepository;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.repository.MaterialRepository;
import com.elevora.mobile.service.AttachmentService;
import com.elevora.mobile.service.AttachmentStorage;
import com.elevora.mobile.service.CrmFieldService;
import java.util.*;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
@Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
public class CrmFieldServiceImpl implements CrmFieldService {
    private final CrmAssignmentRepository assignments;
    private final AttachmentRepository files;
    private final MaterialRepository materials;
    private final AttachmentStorage storage;
    private final AttachmentLimits limits;
    private final WorkflowRepository workflow;
    private final CrmWorkRepository work;
    private final ApprovalHistoryRepository history;
    private final AttachmentStorage signatures;
    private final ObjectMapper json;
    private final Clock clock;

    public CrmFieldServiceImpl(CrmAssignmentRepository assignments, AttachmentRepository files,
            MaterialRepository materials, AttachmentStorage storage, AttachmentLimits limits,
            WorkflowRepository workflow, CrmWorkRepository work, ApprovalHistoryRepository history, ObjectMapper json, Clock clock,
            @Value("${mobile.files.root:${user.home}/.elevora-mobile/files}") Path root) {
        this.workflow = workflow;
        this.work = work;
        this.history = history;
        this.json = json;
        this.clock = clock;
        this.signatures = new PrivateAttachmentStorage(root.resolve("signatures"));
        this.assignments = assignments;
        this.files = files;
        this.materials = materials;
        this.storage = storage;
        this.limits = limits;
    }

    private Scope scope(CrmFieldQuery query) {
        if (query.crmOrganizationId() <= 0 || query.crmTaskId() <= 0 || query.crmUserId() <= 0
                || query.assignmentId() <= 0) throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        return assignments.fieldScope(query).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
    }

    private WorkflowRepository.Submitted submitted(Scope s, CrmFieldQuery query, long event, boolean lock) {
        return workflow.submitted(s,query.assignmentId(),event,lock)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
    }

    private ObjectNode snapshot(Scope s, WorkflowRepository.Submitted row) {
        var data = history.snapshot(s,false,row.id());
        if (!(data instanceof ObjectNode object) || data.at("/content/task/id").asLong(-1) != s.task()
                || data.at("/content/serviceReport/version").asLong(0) < 1
                || data.at("/content/serviceReport/declaredBy").asLong(-1) != s.person()
                || !data.at("/content/serviceReport").hasNonNull("declaredAt")
                || data.at("/content/readiness/percent").asInt(0) != 100) throw conflict();
        return object;
    }

    @Override
    public JsonNode report(CrmFieldQuery query, long event) {
        var s = scope(query);
        var row = submitted(s,query,event,false);
        var data = snapshot(s,row);
        var delivery = (ObjectNode)json.readTree(row.delivery());
        delivery.remove("checksum");
        data.set("delivery",delivery);
        data.put("reviewable", "CRM_BEKLIYOR".equals(row.decision())
                && "onay_bekliyor".equals(row.status()) && row.frozen());
        return data;
    }

    @Override
    public AttachmentService.Content reportFile(CrmFieldQuery query, long event, String part) {
        var s = scope(query);
        var row = submitted(s,query,event,false);
        var data = snapshot(s,row);
        if ("signature".equals(part) && "SIGNED".equals(data.path("signature").asString())
                && row.key()!=null && row.checksum()!=null) {
            return new AttachmentService.Content("image/png",signatures.read(UUID.fromString(row.key()),row.checksum()));
        }
        if (!"pdf".equals(part)) throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        if ("UNSIGNED".equals(data.path("signature").asString())) {
            data.set("delivery",json.readTree(row.delivery()));
        }
        try {
            var bytes = ReportPdf.render(data,clock.instant());
            if (bytes.length > 8*1024*1024) throw new ResponseStatusException(HttpStatus.CONTENT_TOO_LARGE);
            return new AttachmentService.Content("application/pdf",bytes);
        } catch (java.io.IOException ex) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE);
        }
    }

    @Override
    @Transactional
    public long review(CrmReview request) {
        if (request.scope()==null || request.approved()==null || request.reviewer()<=0 || request.reference()<=0
                || request.reviewer()==request.scope().crmUserId() || request.reviewerName()==null
                || request.reviewerName().isBlank() || request.hash()==null || request.hash().isBlank()
                || (!request.approved() && (request.note()==null || request.note().isBlank())))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        var s = scope(request.scope());
        var row = submitted(s,request.scope(),request.event(),true);
        var report = snapshot(s,row).at("/content/serviceReport");
        if (request.submission()!=row.id() || request.version()!=report.path("version").asLong()
                || !request.hash().equals(report.path("contentHash").asString())) throw conflict();
        String outcome = request.approved() ? "CRM_ONAY" : "CRM_IADE";
        if (outcome.equals(row.decision()) && Objects.equals(row.reviewer(),request.reviewer())
                && Objects.equals(row.reference(),request.reference()) && Objects.equals(row.note(),request.note()))
            return row.id();
        if (!"CRM_BEKLIYOR".equals(row.decision()) || !"onay_bekliyor".equals(row.status()) || !row.frozen())
            throw conflict();
        var now = clock.instant().atOffset(ZoneOffset.UTC);
        if (!workflow.review(s,request,outcome,now)) throw conflict();
        String status = request.approved() ? "tamamlandi" : "duzeltme_bekliyor";
        workflow.state(s,status,"DONDURULDU",now);
        workflow.recordReview(s,request,status,now);
        return row.id();
    }

    private static ResponseStatusException conflict() {
        return new ResponseStatusException(HttpStatus.CONFLICT);
    }

    @Override
    public CrmFieldRecords records(CrmFieldQuery query) {
        var scope = scope(query);
        Map<UUID,String> known = query.known() == null ? Map.of() : query.known();
        var removed = new HashSet<>(known.keySet());
        var changed = new ArrayList<CrmFieldRecords.File>();
        for (var entry : files.fieldFiles(scope)) {
            var id = entry.file().id();
            removed.remove(id);
            if (!entry.revision().equals(known.get(id))) changed.add(entry);
        }
        long version = ((Number)materials.state(scope).get("version")).longValue();
        return new CrmFieldRecords(changed, List.copyOf(removed), version,
                Objects.equals(query.materialVersion(),version) ? null : materials.fieldUsage(scope),
                work.recovery(scope,query.expectedStatus()));
    }

    @Override
    public AttachmentService.Content content(CrmFieldQuery query, UUID fileId) {
        var file = files.fieldFile(scope(query),fileId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        if (file.size() <= 0 || file.size() > limits.bytes()
                || !Set.of("image/png","image/jpeg","application/pdf").contains(file.mime())) {
            throw new ResponseStatusException(HttpStatus.UNSUPPORTED_MEDIA_TYPE);
        }
        var bytes = storage.read(fileId,file.checksum());
        if (bytes.length != file.size()) throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE);
        return new AttachmentService.Content(file.mime(),bytes);
    }
}
