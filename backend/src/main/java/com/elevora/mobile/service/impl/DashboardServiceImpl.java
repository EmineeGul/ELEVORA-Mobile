package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.response.DashboardSummary;
import com.elevora.mobile.mapper.DashboardMapper;
import com.elevora.mobile.repository.DashboardRepository;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.DashboardService;
import java.time.Clock;
import java.time.ZoneId;
import org.springframework.context.annotation.Profile;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("!bootstrap")
public class DashboardServiceImpl implements DashboardService {
    private final DashboardRepository repository;
    private final DashboardMapper mapper;
    private final TenantContext tenant;
    private final Clock clock;

    public DashboardServiceImpl(DashboardRepository repository, DashboardMapper mapper, TenantContext tenant, Clock clock) {
        this.repository = repository;
        this.mapper = mapper;
        this.tenant = tenant;
        this.clock = clock;
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public DashboardSummary summary() {
        var identity = tenant.identity();
        var organization = identity.organizationId();
        var person = identity.userId();
        var zone = ZoneId.of(repository.zone(organization));
        var now = clock.instant();
        var date = now.atZone(zone).toLocalDate();
        var start = date.atStartOfDay(zone).toInstant();
        var end = date.plusDays(1).atStartOfDay(zone).toInstant();
        var counts = repository.daily(organization, person, start, end);
        return new DashboardSummary(date, counts.getTotal(), counts.getPending(), counts.getInProgress(),
                counts.getCompleted(), repository.unread(organization, person), repository.urgentCount(organization, person),
                repository.urgent(organization, person).stream().map(row -> mapper.task(row, zone)).toList(),
                repository.today(organization, person, start, end).stream().map(row -> mapper.task(row, zone)).toList(),
                repository.maintenance(organization, person, now).stream().map(row -> mapper.task(row, zone)).toList());
    }
}
