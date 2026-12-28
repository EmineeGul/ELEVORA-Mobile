package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.MaterialCommand;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.*;
import java.math.BigDecimal;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
@Profile("!bootstrap")
@Transactional
@PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
public class MaterialServiceImpl implements MaterialService {
    private final MaterialRepository materials;
    private final TaskRepository tasks;
    private final AttachmentService attachments;
    private final TenantContext tenant;

    public MaterialServiceImpl(MaterialRepository materials,TaskRepository tasks,
            AttachmentService attachments,TenantContext tenant) {
        this.materials=materials;
        this.tasks=tasks;
        this.attachments=attachments;
        this.tenant=tenant;
    }

    private Scope scope(long task) {
        var user=tenant.identity();
        return new Scope(user.organizationId(),user.userId(),task);
    }

    public Map<String,Object> list(long task) {
        var files=attachments.list(task);
        var s=scope(task);
        var result=new LinkedHashMap<>(materials.state(s));
        result.put("catalog",materials.catalog(s));
        result.put("rows",materials.rows(s));
        result.put("editable",files.editable());
        result.put("items",files.items());
        result.put("photos",files.files().stream().filter(f->!f.document()).toList());
        return result;
    }

    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public Map<String,Object> save(long task, MaterialCommand c) {
        var s=scope(task);
        if(!tasks.lockAssignedTask(s.organization(),s.person(),task))throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        var files=attachments.list(task);
        if(!files.editable())throw conflict();
        if(c.requestId()==null || c.kind()==null || !Set.of("STATUS","USE","NEED","PART").contains(c.kind()))throw invalid();
        var replay=materials.replay(s,c);
        if(replay.isPresent()){
            if(!replay.get())throw conflict();
            return list(task);
        }
        var state=materials.state(s);
        if(((Number)state.get("version")).longValue()!=c.version())throw conflict();
        Boolean used=(Boolean)state.get("used");
        var rows=materials.rows(s);
        Long id=c.id();
        if("STATUS".equals(c.kind())){
            if(id!=null || c.remove() || c.used()==null)throw invalid();
            if(!c.used() && rows.stream().anyMatch(r->!"NEED".equals(r.get("kind"))))throw conflict();
            used=c.used();
        }else{
            if(c.remove() && id==null)throw invalid();
            if(id!=null){
                var old=rows.stream().filter(r->c.kind().equals(r.get("kind")) && c.id().equals(r.get("id")))
                        .findFirst().orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND));
                if(!Objects.equals(old.get("catalogId"),c.catalogId()))throw invalid();
            }
            var cat=materials.catalog(s).stream().filter(v->Objects.equals(v.id(),c.catalogId()))
                    .findFirst().orElseThrow(MaterialServiceImpl::invalid);
            boolean need="NEED".equals(c.kind());
            boolean part="PART".equals(c.kind());
            List<String> serials=List.of();
            if(!c.remove()){
                if(id==null && !cat.active() || !cat.unit().equals(c.unit()))throw invalid();
                validateQuantity(c.quantity(),cat.divisible());
                if(c.itemId()!=null && files.items().stream().noneMatch(i->i.id()==c.itemId()))throw invalid();
                if(need){
                    if(blank(c.reason()) || blank(c.priority()) || !Set.of("Normal","Yüksek","Acil").contains(c.priority()))throw invalid();
                }else{
                    if(Boolean.FALSE.equals(used))throw conflict();
                    used=true;
                    if(part)validatePart(c,files);
                    if(c.serials()!=null){
                        if(c.serials().stream().anyMatch(MaterialServiceImpl::blank))throw invalid();
                        serials=c.serials().stream().map(String::strip).toList();
                    }
                    if((cat.tracked() || !serials.isEmpty()) && c.quantity().compareTo(BigDecimal.valueOf(serials.size()))!=0)
                        throw invalid();
                    if(serials.stream().map(v->v.toUpperCase(Locale.ROOT)).distinct().count()!=serials.size())throw conflict();
                }
            }
            if(need)id=materials.need(s,c);
            else{
                id=materials.usage(s,c,cat);
                if(part)materials.part(s,c,id);
                if(!materials.serials(s,c,id,serials))throw conflict();
            }
        }
        materials.record(s,c,id,used);
        return list(task);
    }

    public static void validateQuantity(BigDecimal q,boolean divisible) {
        if(q==null || q.signum()<=0 || q.stripTrailingZeros().scale()>(divisible?3:0)
                || q.compareTo(new BigDecimal("999999999.999"))>0)throw invalid();
    }

    private static void validatePart(MaterialCommand c,AttachmentService.Listing files) {
        if(blank(c.reason()) || blank(c.oldName()) || blank(c.condition()) || blank(c.disposition())
                || !Set.of("Arızalı","Aşınmış","Hasarlı","Kullanım ömrü dolmuş","Diğer").contains(c.condition())
                || !Set.of("Depoya teslim edilecek","İncelemeye gönderilecek","İade edilecek",
                        "Yetkili değerlendirmesi bekleniyor","Diğer").contains(c.disposition())
                || ("Diğer".equals(c.condition()) || "Diğer".equals(c.disposition())) && blank(c.other())
                || c.unreadable() && !blank(c.oldSerial()))throw invalid();
        for(UUID photo:new UUID[]{c.oldPhoto(),c.newPhoto()})
            if(photo!=null && files.files().stream().noneMatch(f->!f.document() && f.id().equals(photo)))throw invalid();
    }

    private static boolean blank(String value){return value==null || value.isBlank();}
    private static ResponseStatusException invalid(){return new ResponseStatusException(HttpStatus.BAD_REQUEST);}
    private static ResponseStatusException conflict(){return new ResponseStatusException(HttpStatus.CONFLICT);}
}
