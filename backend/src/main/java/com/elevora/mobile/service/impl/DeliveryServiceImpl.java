package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.*;
import com.elevora.mobile.dto.request.DeliveryRequest.Fields;
import com.elevora.mobile.dto.response.*;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.repository.DeliveryRepository.Entry;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.*;
import com.elevora.mobile.validation.*;
import java.nio.file.Path;
import java.util.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;
import org.springframework.transaction.support.*;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.ObjectMapper;
import tools.jackson.databind.node.ObjectNode;

@Service
@Profile("!bootstrap")
@Transactional
@PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
public class DeliveryServiceImpl implements DeliveryService {
    private static final String TEXT="Gerçekleştirilen bakım veya servis işlemleri hakkında bilgilendirildim. Servis raporunu inceleme fırsatı buldum ve raporun tarafıma sunulduğunu kabul ediyorum.";
    private static final String VERSION="1.0";
    private static final Set<String> ROLES=Set.of("Bina Yöneticisi","Site Yöneticisi","Apartman Görevlisi",
            "Firma Yetkilisi","Müşteri Temsilcisi","Yetkili Diğer Kişi");
    private static final Set<String> REASONS=Set.of("Müşteri adreste bulunamadı","Bina yetkilisine ulaşılamadı",
            "Müşteri imza vermeyi reddetti","Teknik nedenlerle imza alınamadı","Diğer");
    private final TenantContext tenant;
    private final TaskRepository tasks;
    private final ReportService reports;
    private final DeliveryRepository records;
    private final WorkflowRepository workflow;
    private final AttachmentRepository attachments;
    private final AttachmentStorage storage;
    private final ObjectMapper json;

    public DeliveryServiceImpl(TenantContext tenant, TaskRepository tasks, ReportService reports,
            DeliveryRepository records, WorkflowRepository workflow, AttachmentRepository attachments,
            @Value("${mobile.files.root:${user.home}/.elevora-mobile/files}") Path root, ObjectMapper json) {
        this.tenant=tenant;
        this.tasks=tasks;
        this.reports=reports;
        this.records=records;
        this.workflow=workflow;
        this.attachments=attachments;
        this.storage=new PrivateAttachmentStorage(root.resolve("signatures"));
        this.json=json;
    }

    private Scope scope(long id) {
        var u=tenant.identity();
        var s=new Scope(u.organizationId(),u.userId(),id);
        if (!tasks.lockAssignedTask(s.organization(),s.person(),id)) throw missing();
        return s;
    }

    public Delivery read(long id) {
        var s=scope(id);
        return state(s,reports.read(id),records.latest(s));
    }

    private Delivery state(Scope s, ServiceReport report, Entry e) {
        var d=report.draft();
        if (d==null || d.number()==null) throw missing();
        boolean declared=d.declaredAt()!=null;
        boolean complete=report.readiness().percent()==100 && report.readiness().errors().isEmpty() && declared;
        boolean current=e!=null && e.owner()==s.person() && e.invalidated()==null &&
                e.reportVersion()==d.version() && e.hash().equals(d.contentHash());
        boolean changed=e!=null && (!current || !declared && !"DRAFT".equals(e.status()));
        boolean signed=current && complete && "SIGNED".equals(e.status());
        boolean required=records.requiresNewSignature(s,d.version());
        boolean unsigned=current && complete && !required && "UNSIGNED".equals(e.status()) && justified(e.fields());
        if (signed) bytes(e);
        Fields fields=current?e.fields():null;
        var checks=new LinkedHashMap<String,Boolean>();
        checks.put("Teknik işlem kayıtları",report.readiness().errors().isEmpty());
        var sections=report.readiness().sections();
        checks.put("Zorunlu kontrol ve test kayıtları",Boolean.TRUE.equals(sections.getOrDefault("Kontrol ve testler",
                sections.get("Teknik işlem ve kontroller"))) && sections.getOrDefault("Zorunlu fotoğraflar",true));
        checks.put("Servis raporu doğrulaması",complete);
        checks.put("Teknisyen beyanı",declared);
        boolean attempt=fields!=null && fields.unsigned();
        checks.put("Teslim alan kişi bilgileri",attempt?null:Boolean.valueOf(recipient(fields)));
        checks.put("Müşteri teslim beyanı",attempt?null:Boolean.valueOf(signed));
        checks.put(attempt?"İmzasız gönderim gerekçesi":"Müşteri imzası",signed||unsigned);
        return new Delivery(e==null?0:e.version(),current?e.id():null,changed?"INVALID":current?e.status():"EMPTY",
            fields,current?e.attempt():null,signed?e.signed():null,signed?e.signed():null,
            signed?e.declaration():TEXT,signed?e.declarationVersion():VERSION,changed,
            report.editable() && (signed||unsigned),checks,d.contentHash(),d.version(),required);
    }

    private static boolean filled(String value) { return value!=null && !value.isBlank(); }
    private static boolean justified(Fields f) {
        return f!=null && f.unsigned() && filled(f.reason()) && REASONS.contains(f.reason())
                && filled(f.explanation()) && f.explanation().length()<=1000;
    }
    private static boolean recipient(Fields f) {
        return f!=null && filled(f.name()) && filled(f.authority()) && ROLES.contains(f.authority())
            && (!"Yetkili Diğer Kişi".equals(f.authority()) || filled(f.other()));
    }

    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public Delivery save(long id, DeliveryRequest input, Action action) {
        var s=scope(id);
        var report=reports.read(id);
        var d=report.draft();
        var req=input.report();
        var old=records.latest(s);
        if (!report.editable() || d==null || d.number()==null || !Objects.equals(req.deliveryVersion(),old==null?0L:old.version())
            || !Objects.equals(req.reportVersion(),d.version()) || !Objects.equals(req.lockVersion(),d.lockVersion())
            || !Objects.equals(req.version(),report.content().get("formVersion")) || !d.contentHash().equals(req.contentHash())
            || old!=null && old.owner()!=s.person() && old.invalidated()==null) throw conflict();
        String snapshot=action==Action.DRAFT?null:reports.snapshot(id,req,report.detail().workTime().milliseconds());
        var f=input.fields();
        if (json.writeValueAsString(f).contains("\\u0000") || f.evidenceId()!=null && (!f.unsigned() ||
                attachments.entries(s).stream().noneMatch(a->!a.deleted() && a.file().id().equals(input.fields().evidenceId())))) throw invalid();
        if (filled(f.authority()) && !ROLES.contains(f.authority()) || filled(f.reason()) && !REASONS.contains(f.reason()))
            throw invalid();
        boolean sign=action==Action.SIGNED;
        if (!sign && (input.png()!=null || input.accepted()) || sign && (!recipient(f) || f.unsigned()
                || !input.accepted() || !VERSION.equals(input.declarationVersion()))) throw invalid();
        if (action==Action.UNSIGNED && (!justified(f) || records.requiresNewSignature(s,d.version()))) throw invalid();
        if (f.unsigned()) f=new Fields(null,null,null,null,true,f.reason(),f.explanation(),f.comment(),f.evidenceId());
        else f=new Fields(f.name(),f.authority(),"Yetkili Diğer Kişi".equals(f.authority())?f.other():null,
                f.phone(),false,null,null,f.comment(),null);
        byte[] image=sign?SignatureImage.decode(input.png()):null;
        UUID key=sign?UUID.randomUUID():null;
        String checksum=sign?FileContent.hash(image):null;
        if (!records.insert(s,"bakim".equals(report.detail().task().type()),req.deliveryVersion()+1,
                action.name(),f,snapshot,sign?TEXT:null,sign?VERSION:null,key,checksum)) throw invalid();
        if (sign) {
            storage.put(key,image);
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void beforeCommit(boolean readOnly) {
                    storage.read(key,checksum);
                }

                @Override
                public void afterCompletion(int status) {
                    if (status==STATUS_ROLLED_BACK) storage.remove(key);
                }
            });
        }
        return state(s,report,records.latest(s));
    }

    private byte[] bytes(Entry e) {
        return storage.read(UUID.fromString(e.key()),e.checksum());
    }

    public byte[] image(long id, long signatureId) {
        var u=tenant.identity();
        var s=new Scope(u.organizationId(),u.userId(),id);
        var entry=records.latest(s);
        if (entry==null || entry.id()!=signatureId || entry.invalidated()!=null || !"SIGNED".equals(entry.status())) throw missing();
        if (entry.owner()==s.person()) {
            if (!"SIGNED".equals(read(id).status())) throw missing();
        } else if (u.role()!=MobileRole.COMPANY_ADMIN || workflow.pending(s.organization(),s.person(),null).stream()
            .noneMatch(p->p.task()==id && p.sender()==entry.owner() &&
                json.readTree(p.content()).path("delivery").path("id").asLong(-1)==signatureId)) throw missing();
        return bytes(entry);
    }

    @Transactional(propagation=Propagation.MANDATORY)
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public String bind(long id, Submission request, String snapshot) {
        var s=scope(id);
        var e=records.latest(s);
        if (e==null || e.owner()!=s.person() || e.invalidated()!=null || "DRAFT".equals(e.status())) throw invalid();
        if (!Objects.equals(request.deliveryVersion(),e.version()) || !Objects.equals(request.reportVersion(),e.reportVersion())
            || !e.hash().equals(request.contentHash())) throw conflict();
        if ("SIGNED".equals(e.status())) bytes(e);
        else if (!"UNSIGNED".equals(e.status()) || !justified(e.fields())
                || records.requiresNewSignature(s,e.reportVersion())) throw invalid();
        var tree=(ObjectNode)json.readTree(snapshot);
        var delivery=tree.putObject("delivery");
        delivery.put("id",e.id());
        delivery.put("version",e.version());
        delivery.put("status",e.status());
        delivery.put("checksum",e.checksum());
        delivery.set("fields",json.valueToTree(e.fields()));
        delivery.put("declaration",e.declaration());
        delivery.put("declarationVersion",e.declarationVersion());
        delivery.put("attemptedAt",e.attempt().toString());
        if (e.signed()!=null) {
            delivery.put("signedAt",e.signed().toString());
            delivery.put("deliveredAt",e.signed().toString());
        }
        return json.writeValueAsString(tree);
    }

    private static ResponseStatusException missing() { return new ResponseStatusException(HttpStatus.NOT_FOUND); }
    private static ResponseStatusException conflict() { return new ResponseStatusException(HttpStatus.CONFLICT); }
    private static ResponseStatusException invalid() { return new ResponseStatusException(HttpStatus.UNPROCESSABLE_CONTENT); }
}
