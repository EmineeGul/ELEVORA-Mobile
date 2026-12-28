package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.ReportDraft;
import com.elevora.mobile.dto.request.Submission;
import com.elevora.mobile.dto.response.*;
import com.elevora.mobile.dto.response.ServiceReport.*;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.*;
import java.math.BigDecimal;
import java.security.*;
import java.time.*;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.ObjectMapper;

@Service
@Profile("!bootstrap")
@Transactional
@PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
public class ReportServiceImpl implements ReportService {
    private final TenantContext tenant;
    private final TaskRepository tasks;
    private final TaskService details;
    private final ReportRepository reports;
    private final MaintenanceService maintenance;
    private final FaultService faults;
    private final MaterialRepository materials;
    private final AttachmentRepository attachments;
    private final ObjectMapper json;
    private final Clock clock;

    public ReportServiceImpl(TenantContext tenant, TaskRepository tasks, TaskService details, ReportRepository reports,
            MaintenanceService maintenance, FaultService faults, MaterialRepository materials,
            AttachmentRepository attachments, ObjectMapper json, Clock clock) {
        this.tenant=tenant;
        this.tasks=tasks;
        this.details=details;
        this.reports=reports;
        this.maintenance=maintenance;
        this.faults=faults;
        this.materials=materials;
        this.attachments=attachments;
        this.json=json;
        this.clock=clock;
    }

    private Scope scope(long id, boolean lock) {
        var user=tenant.identity();
        var s=new Scope(user.organizationId(),user.userId(),id);
        if (lock && !tasks.lockAssignedTask(s.organization(),s.person(),id)) throw missing();
        return s;
    }

    @Override
    @Transactional(readOnly=true,isolation=Isolation.REPEATABLE_READ)
    public ServiceReport read(long id) {
        return assemble(scope(id,false));
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public ServiceReport save(long id, ReportDraft input) {
        var s=scope(id,true);
        var report=assemble(s);
        var old=report.draft();
        if (!report.editable() || !input.sourceHash().equals(report.sourceHash())
                || input.lockVersion()!=old.lockVersion()) throw conflict();
        if (input.suggestions().contains(ReportDraft.Suggestion.NONE)
                && (input.suggestions().size()>1 || !input.recommendations().isBlank())
                || input.description().contains("\0") || input.recommendations().contains("\0")) throw invalid();
        String hash=hash(List.of(report.sourceHash(),input.description(),input.recommendations(),
                input.suggestions().stream().map(Enum::name).sorted().toList()));
        long version=old.version()+(hash.equals(old.contentHash()) ? 0 : 1);
        if (!reports.save(s,input,hash,version)) throw conflict();
        return assemble(s);
    }

    @Override
    @Transactional(propagation=Propagation.MANDATORY)
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public String snapshot(long id, Submission request, long milliseconds) {
        var report=assemble(scope(id,true));
        var draft=report.draft();
        if (!report.editable() || draft.contentHash()==null || !report.readiness().errors().isEmpty()) throw invalid();
        if (!request.version().equals(report.content().get("formVersion"))
                || !Objects.equals(request.reportVersion(),draft.version())
                || !Objects.equals(request.lockVersion(),draft.lockVersion())
                || !draft.contentHash().equals(request.contentHash())) throw conflict();
        if (report.readiness().percent()!=100 || draft.declaredAt()==null) throw invalid();
        var content=new LinkedHashMap<>(report.content());
        content.put("breakMilliseconds",report.breakMilliseconds());
        content.put("serviceReport",draft);
        content.put("milliseconds",milliseconds);
        content.put("readiness",report.readiness());
        return json.writeValueAsString(content);
    }

    private ServiceReport assemble(Scope s) {
        long id=s.task();
        boolean admin=tenant.identity().role()==MobileRole.COMPANY_ADMIN;
        var detail=admin ? details.assignedFaultDetail(id) : details.detail(id);
        String type=detail.task().type();
        if (!Set.of("ariza","kontrol").contains(type) && (admin || !"bakim".equals(type))) throw missing();
        var events=reports.events(s);
        var now=clock.instant();
        Long breaks=breakTime(events,now);
        if (Set.of("onay_bekliyor","tamamlandi","duzeltme_bekliyor").contains(detail.task().status())) {
            var record=reports.latest(s);
            var content=new LinkedHashMap<String,Object>();
            if (record!=null && record.content()!=null) {
                var tree=json.readTree(record.content());
                for (String key:List.of("draft","categories","task","report","materials","materialState",
                        "attachments","milliseconds","savedAt","technician","assessment","formVersion","evidenceItems",
                        "quantitiesByUnit"))
                    if (tree.has(key)) content.put(key,tree.get(key));
                if (tree.has("delivery")) content.put("deliveryStatus",tree.path("delivery").path("status").asString());
                if (tree.has("serviceReport")) {
                    if (tree.has("breakMilliseconds")) breaks=tree.get("breakMilliseconds").asLong();
                    return new ServiceReport(detail,false,true,content,json.treeToValue(tree.get("serviceReport"),Draft.class),
                            null,json.treeToValue(tree.get("readiness"),Readiness.class),record.submitted().toInstant(),breaks,events);
                }
            }
            return new ServiceReport(detail,false,true,content,null,null,null,
                    record==null ? null : record.submitted().toInstant(),breaks,events);
        }

        var content=new LinkedHashMap<String,Object>();
        var sections=new LinkedHashMap<String,Boolean>();
        sections.put("Görev bilgileri",true);
        List<String> errors;
        boolean editable;
        if ("bakim".equals(type)) {
            var op=maintenance.read(id);
            editable=op.editable();
            errors=op.readiness().errors();
            content.put("draft",op.draft());
            content.put("formVersion",op.draft().version());
            content.put("categories",op.categories());
            content.put("savedAt",op.savedAt());
            var assessment=op.draft().assessment();
            content.put("assessment",assessment==null ? null : switch(assessment) {
                case SUITABLE -> "Kullanıma Uygun";
                case FOLLOW_UP -> "Ek Müdahale Gerekiyor";
                case UNSAFE -> "Kullanım Dışı";
            });
            sections.put("Teknik işlem ve kontroller",errors.isEmpty());
            sections.put("Son teknik değerlendirme",assessment!=null && op.readiness().allowedAssessments().contains(assessment));
        } else {
            var op=faults.read(id);
            editable=op.editable();
            errors=op.readiness().errors();
            content.put("draft",op.draft());
            content.put("formVersion",op.draft().version());
            content.put("categories",op.categories());
            content.put("savedAt",op.savedAt());
            content.put("report",op.report());
            var recommendation=op.draft().recommendation();
            content.put("assessment",recommendation==null ? null : switch(recommendation) {
                case REOPEN -> "Kullanıma Uygun";
                case KEEP_OUT -> "Kullanım Dışı";
                case AUTHORIZED_REVIEW -> "Değerlendirme Bekliyor";
            });
            sections.put("Teknik işlem ve takip",errors.isEmpty());
            sections.put("Kontrol ve testler",op.readiness().stages().get("checks"));
            sections.put("Son teknik değerlendirme",op.readiness().stages().get("assessment"));
        }
        content.put("technician",detail.technician());
        content.put("task",detail.task());
        var entries=attachments.entries(s);
        var files=entries.stream().filter(e->!e.deleted()).map(AttachmentRepository.Entry::file).toList();
        content.put("attachments",files);
        var evidence=reports.evidenceItems(s);
        content.put("evidenceItems",evidence);
        if (!evidence.isEmpty()) {
            boolean complete=evidence.stream().allMatch(item->files.stream()
                    .anyMatch(file->!file.document() && item.equals(file.itemId())));
            sections.put("Zorunlu fotoğraflar",complete);
        }
        var state=materials.state(s);
        var rows=materials.rows(s);
        content.put("materialState",state);
        content.put("materials",rows);
        var quantities=new TreeMap<String,BigDecimal>();
        for (var row:rows) {
            if (!"NEED".equals(row.get("kind"))) {
                quantities.merge((String)row.get("unit"),new BigDecimal(row.get("quantity").toString()),BigDecimal::add);
            }
        }
        content.put("quantitiesByUnit",quantities);
        // PDD-014 permits a usage preference without imposing a new submission prerequisite.
        if (!rows.isEmpty()) {
            var codes=new HashMap<Long,String>();
            materials.catalog(s).forEach(item->codes.put(item.id(),item.code()));
            rows.forEach(row->row.put("code",codes.get(row.get("catalogId"))));
        }
        // Exclude derived clock fields and presentation data from the declaration.
        var source=new LinkedHashMap<>(content);
        // Hash operation sets in a deterministic order across JVM restarts.
        var normalized=json.valueToTree(content.get("draft"));
        if (normalized instanceof tools.jackson.databind.node.ObjectNode object) {
            var operations=new TreeSet<String>();
            object.get("operations").forEach(value->operations.add(value.asString()));
            object.set("operations",json.valueToTree(operations));
            source.put("draft",object);
        }
        source.put("fileHistory",entries.stream().map(e->e.file().id()).toList());
        source.remove("task");
        var task=detail.task();
        source.put("assignment",Arrays.asList(s.organization(),id,s.person(),type,task.number(),task.title(),
                task.customerId(),task.elevatorId(),task.description(),task.priority(),task.scheduled(),task.deadline()));
        String sourceHash=hash(source);
        var d=reports.find(s);
        if (d==null) d=new Draft(null,0,0,"","",List.of(),null,null,null,null,null);
        String current=hash(List.of(sourceHash,d.description(),d.recommendations(),new TreeSet<>(d.suggestions())));
        boolean valid=Objects.equals(d.declaredBy(),s.person()) && current.equals(d.contentHash());
        if (!valid) d=new Draft(d.number(),d.version(),d.lockVersion(),d.description(),d.recommendations(),
                d.suggestions(),d.author(),null,null,d.contentHash(),d.savedAt());
        sections.put("Servis raporu açıklaması",!d.description().isBlank());
        sections.put("Teknisyen beyanı",valid);
        String delivery=reports.deliveryStatus(s);
        if (delivery!=null) content.put("deliveryStatus",!valid && !"DRAFT".equals(delivery)?"INVALID":delivery);
        int percent=(int)Math.round(100.0*sections.values().stream().filter(Boolean.TRUE::equals).count()/sections.size());
        return new ServiceReport(detail,editable && detail.workTime().running(),false,content,d,sourceHash,
                new Readiness(percent,sections,errors),null,breaks,events);
    }

    static Long breakTime(List<Event> events, Instant now) {
        Instant start=null;
        long total=0;
        for (var event:events) {
            if ("ARA_VERILDI".equals(event.name())) start=event.time();
            if ("GOREVE_DEVAM_EDILDI".equals(event.name()) && start!=null) {
                total+=Duration.between(start,event.time()).toMillis();
                start=null;
            }
        }
        return total+(start==null ? 0 : Duration.between(start,now).toMillis());
    }

    private String hash(Object value) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(json.writeValueAsBytes(value)));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException(ex);
        }
    }

    private static ResponseStatusException missing() { return new ResponseStatusException(HttpStatus.NOT_FOUND); }
    private static ResponseStatusException conflict() { return new ResponseStatusException(HttpStatus.CONFLICT); }
    private static ResponseStatusException invalid() { return new ResponseStatusException(HttpStatus.UNPROCESSABLE_CONTENT); }
}
