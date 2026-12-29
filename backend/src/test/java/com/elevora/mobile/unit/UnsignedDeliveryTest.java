package com.elevora.mobile.unit;

import com.elevora.mobile.dto.request.DeliveryRequest;
import com.elevora.mobile.dto.request.Submission;
import com.elevora.mobile.dto.response.ServiceReport;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.security.*;
import com.elevora.mobile.service.*;
import com.elevora.mobile.service.impl.DeliveryServiceImpl;
import java.nio.file.Path;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.ObjectMapper;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class UnsignedDeliveryTest {
    @Test
    void draftNeedsReasonAndExplanationBeforeBinding(@TempDir Path root) {
        var tenant = mock(TenantContext.class);
        when(tenant.identity()).thenReturn(new AccessIdentity(3, 2, MobileRole.FIELD_PERSONNEL, UUID.randomUUID()));
        var tasks = mock(TaskRepository.class);
        when(tasks.lockAssignedTask(2,3,6)).thenReturn(true);
        var records = mock(DeliveryRepository.class);
        var reports = mock(ReportService.class);
        var report = mock(ServiceReport.class, RETURNS_DEEP_STUBS);
        when(reports.read(6)).thenReturn(report);
        when(report.editable()).thenReturn(true);
        when(report.content()).thenReturn(java.util.Map.of("formVersion",1L));
        when(report.detail().task().type()).thenReturn("bakim");
        when(report.draft()).thenReturn(new ServiceReport.Draft("SR",1,1,"ok",null,null,3L,3L,Instant.now(),"hash",Instant.now()));
        when(report.readiness()).thenReturn(new ServiceReport.Readiness(100,java.util.Map.of(),java.util.List.of()));
        var json = new ObjectMapper();
        var service = new DeliveryServiceImpl(tenant,tasks,reports,records,null,null,root,json);
        var scope = new MaintenanceRepository.Scope(2,3,6);
        var draft = new DeliveryRequest.Fields(null,null,null,null,true,null,null,"yorum",null);
        var valid = new DeliveryRequest.Fields(null,null,null,null,true,"Diğer","Yetkili toplantıda","yorum",null);
        var old = new DeliveryRepository.Entry(1,2,3,"DRAFT",draft,1,"hash",null,null,null,null,null,null,null);
        var saved = new DeliveryRepository.Entry(2,3,3,"UNSIGNED",valid,1,"hash",null,null,Instant.now(),null,null,null,null);
        when(records.latest(scope)).thenReturn(old);
        var version = new Submission(1L,1L,1L,"hash",2L);
        assertFalse(service.read(6).ready());
        assertEquals(422,assertThrows(ResponseStatusException.class, () -> service.save(6,
            new DeliveryRequest(version,draft,false,null,null),DeliveryService.Action.UNSIGNED)).getStatusCode().value());
        when(reports.snapshot(eq(6L),eq(version),anyLong())).thenReturn("{}");
        when(records.insert(scope,true,3,"UNSIGNED",valid,"{}",null,null,null,null)).thenReturn(true);
        when(records.latest(scope)).thenReturn(old,saved);
        assertTrue(service.save(6,new DeliveryRequest(version,valid,false,null,null),DeliveryService.Action.UNSIGNED).ready());
        var current = new Submission(1L,1L,1L,"hash",3L);
        assertEquals("UNSIGNED",json.readTree(service.bind(6,current,"{}")).at("/delivery/status").asString());
        when(records.requiresNewSignature(scope,1)).thenReturn(true);
        assertThrows(ResponseStatusException.class, () -> service.bind(6,current,"{}"));
        assertThrows(ResponseStatusException.class, () -> service.bind(7,current,"{}"));
    }
}
