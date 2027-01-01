package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.NotificationQuery;
import com.elevora.mobile.dto.response.NotificationPage;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.repository.DashboardRepository;
import com.elevora.mobile.repository.WorkflowRepository;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.NotificationService;
import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import org.springframework.context.annotation.Profile;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("!bootstrap")
public class NotificationServiceImpl implements NotificationService {
    private final TenantContext tenant;
    private final WorkflowRepository workflow;
    private final DashboardRepository dashboard;
    private final Clock clock;
    @org.springframework.beans.factory.annotation.Autowired(required = false)
    private com.elevora.mobile.service.CrmTaskAssetService assets;

    public NotificationServiceImpl(TenantContext tenant, WorkflowRepository workflow,
            DashboardRepository dashboard, Clock clock) {
        this.tenant = tenant;
        this.workflow = workflow;
        this.dashboard = dashboard;
        this.clock = clock;
    }

    @Override
    @PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
    @Transactional
    public NotificationPage list(NotificationQuery query) {
        var user = tenant.identity();
        if (user.role() == MobileRole.FIELD_PERSONNEL) {
            var zone = ZoneId.of(dashboard.zone(user.organizationId()));
            var tomorrow = LocalDate.now(clock.withZone(zone)).plusDays(1);
            dashboard.remind(user.organizationId(), user.userId(), tomorrow.atStartOfDay(zone).toInstant(),
                    tomorrow.plusDays(1).atStartOfDay(zone).toInstant(), tomorrow.toString());
        }
        return page(query);
    }

    @Override
    @PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
    @Transactional
    public NotificationPage markAllRead(NotificationQuery query) {
        var user = tenant.identity();
        // Filters only shape the returned page, never the update.
        workflow.markAllRead(user.organizationId(), user.userId());
        return page(query);
    }

    private NotificationPage page(NotificationQuery query) {
        if (query.search() != null && query.search().indexOf(0) >= 0 ||
                query.dateFrom() != null && (query.dateFrom().getYear() < 1 || query.dateFrom().getYear() > 9999) ||
                query.dateTo() != null && (query.dateTo().getYear() < 1 || query.dateTo().getYear() > 9999) ||
                query.dateFrom() != null && query.dateTo() != null && query.dateFrom().isAfter(query.dateTo())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
        var user = tenant.identity();
        var zone = ZoneId.of(dashboard.zone(user.organizationId()));
        boolean admin = user.role() == MobileRole.COMPANY_ADMIN;
        var records = workflow.notifications(user.organizationId(), user.userId(), admin,
                query, zone);
        var items = records.items();
        if (assets != null) {
            var labels = assets.labels(items.stream().map(NotificationPage.Item::crmTaskId).toList());
            items = items.stream().map(item -> item.withLabels(labels)).toList();
        }
        return new NotificationPage(items, records.counts(), records.filteredTotal(), query.page(),
                (query.page() + 1L) * query.size() < records.filteredTotal(), LocalDate.now(clock.withZone(zone)));
    }

    @Override
    @PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
    @Transactional
    public NotificationPage.ReadStatus setRead(long id, boolean read) {
        var user = tenant.identity();
        long org = user.organizationId();
        long person = user.userId();
        var status = workflow.setNotificationRead(org, person, id, read)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        var timestamp = status.readAt() == null ? null : NotificationPage.timestamp(
                status.readAt().atZoneSameInstant(ZoneId.of(dashboard.zone(org))).toOffsetDateTime());
        return new NotificationPage.ReadStatus(status.read(), timestamp, dashboard.unread(org, person));
    }
}
