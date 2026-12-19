package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.HistoryQuery;
import com.elevora.mobile.dto.response.ApprovalPage;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.ApprovalHistoryService;
import java.io.IOException;
import java.time.*;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.node.ArrayNode;

@Service
@Profile("!bootstrap")
@PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
@Transactional(readOnly=true,isolation=Isolation.REPEATABLE_READ)
public class ApprovalHistoryServiceImpl implements ApprovalHistoryService {
    private final TenantContext tenant;
    private final ApprovalHistoryRepository records;
    private final DashboardRepository dashboard;
    private final TaskRepository tasks;
    private final Clock clock;

    public ApprovalHistoryServiceImpl(TenantContext tenant,ApprovalHistoryRepository records,
            DashboardRepository dashboard,TaskRepository tasks,Clock clock) {
        this.tenant=tenant;
        this.records=records;
        this.dashboard=dashboard;
        this.tasks=tasks;
        this.clock=clock;
    }

    private boolean admin() { return tenant.identity().role()==MobileRole.COMPANY_ADMIN; }

    private Scope scope(long task) {
        var u=tenant.identity();
        return new Scope(u.organizationId(),u.userId(),task);
    }

    public ApprovalPage list(HistoryQuery q,boolean statistics) {
        var s=scope(0);
        if (q.search()!=null && q.search().indexOf(0)>=0) throw bad();
        if ((q.dateFrom()==null)!=(q.dateTo()==null) || q.dateFrom()!=null &&
            (q.dateTo().isBefore(q.dateFrom()) || q.dateTo().getYear()>9999 || q.dateFrom().getYear()<1)) throw bad();
        var zone=ZoneId.of(dashboard.zone(s.organization()));
        var data=records.list(s,admin(),q,zone,statistics);
        String revision=data.path("revision").asString("");
        if(q.revision()!=null && !q.revision().equals(revision)) throw new ResponseStatusException(HttpStatus.CONFLICT);
        long total=data.get("total").asLong();
        return new ApprovalPage(data.get("items"),data.get("counts"),total,q.page(),
            (q.page()+1L)*q.size()<total,revision,dashboard.unread(s.organization(),s.person()),LocalDate.now(clock.withZone(zone)));
    }

    public JsonNode options(String field,String search) {
        if(!field.matches("customerId|elevatorId") || !search.matches("[0-9]{0,19}")) throw bad();
        return records.options(scope(0),admin(),field.equals("customerId"),search);
    }

    public ApprovalPage.Section section(long id,int page,boolean timeline) {
        if(page<0) throw bad();
        var s=scope(id);
        var row=tasks.detail(s.organization(),s.person(),id).orElseThrow(ApprovalHistoryServiceImpl::missing);
        if(admin() && !row.task().type().matches("ariza|kontrol")) throw missing();
        var items=(ArrayNode)(timeline?records.timeline(s,page):records.reviews(s,admin(),page));
        boolean more=items.size()>20;
        if(more) items.remove(20);
        return new ApprovalPage.Section(items,more);
    }

    public JsonNode report(long id,long submission) {
        var data=records.snapshot(scope(id),admin(),submission);
        if(data==null || data.at("/content/task/id").asLong(-1)!=id ||
            data.at("/content/serviceReport/version").asLong(0)<1) throw missing();
        return data;
    }

    public ApprovalPage.Pdf pdf(long id,long submission,String decision) {
        var data=report(id,submission);
        String current=data.path("decision").asString();
        if(decision!=null && !decision.equals(current)) throw new ResponseStatusException(HttpStatus.CONFLICT);
        try {
            byte[] bytes=ReportPdf.render(data,clock.instant());
            if(bytes.length>8*1024*1024) throw new ResponseStatusException(HttpStatus.CONTENT_TOO_LARGE);
            return new ApprovalPage.Pdf("rapor-"+id+"-"+submission+"-v"+data.at("/content/serviceReport/version").asLong()
                +"-"+current+".pdf",bytes);
        } catch(IOException ex) { throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE); }
    }

    private static ResponseStatusException missing() { return new ResponseStatusException(HttpStatus.NOT_FOUND); }
    private static ResponseStatusException bad() { return new ResponseStatusException(HttpStatus.BAD_REQUEST); }
}
