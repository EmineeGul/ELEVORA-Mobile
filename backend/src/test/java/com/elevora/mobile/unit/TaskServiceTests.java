package com.elevora.mobile.unit;

import com.elevora.mobile.dto.request.TaskQuery;
import com.elevora.mobile.dto.response.TaskPage;
import com.elevora.mobile.dto.response.TaskDetail;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.mapper.TaskMapper;
import com.elevora.mobile.repository.DashboardRepository;
import com.elevora.mobile.repository.TaskRepository;
import com.elevora.mobile.security.AccessIdentity;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.impl.TaskServiceImpl;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class TaskServiceTests {
    @Test
    void clockUsesOnlyActiveIntervalAndNeverSubtractsTime() {
        var tasks = mock(TaskRepository.class);
        var dashboard = mock(DashboardRepository.class);
        var tenant = mock(TenantContext.class);
        var now = Instant.parse("2026-12-13T22:00:00Z");
        when(tenant.identity()).thenReturn(new AccessIdentity(5,7,MobileRole.FIELD_PERSONNEL,UUID.randomUUID()));
        when(dashboard.zone(7)).thenReturn("Europe/Istanbul");
        var service = new TaskServiceImpl(tasks,dashboard,tenant,new TaskMapper(),Clock.fixed(now,ZoneOffset.UTC), Optional.empty());
        for (String status : List.of("devam_ediyor","onay_bekliyor","duzeltme_bekliyor","tamamlandi")) {
            var row = new TaskRepository.Row(9,"T","Bakım","bakim",status,"orta",null,null,null,null,null,null,0,0,null);
            for (long offset : new long[]{-5000,5000}) {
                when(tasks.detail(7,5,9)).thenReturn(Optional.of(new TaskRepository.DetailRow(row,null,"CALISILIYOR",
                        now,now.minusSeconds(86400),null,2500L,now.plusMillis(offset))));
                var timer = service.detail(9).workTime();
                assertEquals("devam_ediyor".equals(status),timer.running());
                assertEquals(timer.running() && offset < 0 ? 7500L : 2500L,timer.milliseconds());
            }
        }
    }
    @Test
    void closedAndApprovalStatesNeverOfferStartOrAnOverdueBadge() {
        var tasks = mock(TaskRepository.class);
        var dashboard = mock(DashboardRepository.class);
        var tenant = mock(TenantContext.class);
        var now = Instant.parse("2026-12-13T22:00:00Z");
        var clock = Clock.fixed(now, ZoneOffset.UTC);
        when(tenant.identity()).thenReturn(new AccessIdentity(5, 7, MobileRole.FIELD_PERSONNEL, UUID.randomUUID()));
        when(dashboard.zone(7)).thenReturn("Europe/Istanbul");
        var service = new TaskServiceImpl(tasks, dashboard, tenant, new TaskMapper(), clock, Optional.empty());

        for (String status : List.of("onay_bekliyor", "tamamlandi", "kapatildi", "iptal_edildi")) {
            var row = new TaskRepository.Row(9, "GRV-9", "Bakım", "bakim", status, "kritik",
                    null, null, null, null, now.minusSeconds(60), null, 0, 0, null);
            when(tasks.detail(7, 5, 9)).thenReturn(Optional.of(
                    new TaskRepository.DetailRow(row, null, "TASLAK", now, null, null)));
            var detail = service.detail(9);
            assertFalse(detail.task().overdue(), status);
            assertNotEquals(TaskDetail.Action.START, detail.action(), status);
        }
    }

    @Test
    void searchKeepsOriginalTurkishLettersUntilSqlComparison() {
        var tasks = mock(TaskRepository.class);
        var dashboard = mock(DashboardRepository.class);
        var tenant = mock(TenantContext.class);
        when(tenant.identity()).thenReturn(new AccessIdentity(5, 7, MobileRole.FIELD_PERSONNEL, UUID.randomUUID()));
        when(dashboard.zone(7)).thenReturn("Europe/Istanbul");
        when(tasks.list(any())).thenReturn(new TaskRepository.Result(List.of(), 0, new TaskPage.Counts(0, 0, 0, 0, 0)));
        var service = new TaskServiceImpl(tasks, dashboard, tenant, new TaskMapper(), Clock.systemUTC(), Optional.empty());
        service.list(new TaskQuery("  İğne Işık ÇÖŞÜ  ", null, null, null, null, null,
                null, null, null, null, null, null, null));
        verify(tasks).list(argThat(c -> c.search().equals("İğne Işık ÇÖŞÜ")));
    }

    @Test
    void companyDateAndWeeklyRangeUseLocalMidnight() {
        var tasks = mock(TaskRepository.class);
        var dashboard = mock(DashboardRepository.class);
        var tenant = mock(TenantContext.class);
        var clock = Clock.fixed(Instant.parse("2026-12-13T22:00:00Z"), ZoneOffset.UTC);
        when(tenant.identity()).thenReturn(new AccessIdentity(5, 7, MobileRole.FIELD_PERSONNEL, UUID.randomUUID()));
        when(dashboard.zone(7)).thenReturn("Europe/Istanbul");
        when(tasks.list(any())).thenReturn(new TaskRepository.Result(List.of(), 0, new TaskPage.Counts(0, 0, 0, 0, 0)));
        var service = new TaskServiceImpl(tasks, dashboard, tenant, new TaskMapper(), clock, Optional.empty());

        var page = service.list(new TaskQuery("  bakım  ", null, null, null, null, TaskQuery.DateRange.week,
                null, null, null, null, null, null, null));
        var captor = ArgumentCaptor.forClass(TaskRepository.Criteria.class);
        verify(tasks).list(captor.capture());
        var criteria = captor.getValue();
        assertAll(
                () -> assertEquals(7, criteria.organization()),
                () -> assertEquals(5, criteria.person()),
                () -> assertEquals("bakım", criteria.search()),
                () -> assertEquals(Instant.parse("2026-12-13T21:00:00Z"), criteria.from()),
                () -> assertEquals(Instant.parse("2026-12-20T21:00:00Z"), criteria.until()),
                () -> assertEquals("2026-12-14", page.companyDate().toString()),
                () -> assertEquals(20, page.size()),
                () -> assertFalse(page.hasNext()));
    }
}
