package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.response.Performance;
import com.elevora.mobile.dto.response.Performance.*;
import com.elevora.mobile.repository.DashboardRepository;
import com.elevora.mobile.repository.PerformanceRepository;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.PerformanceService;
import java.math.BigDecimal;
import java.time.*;
import java.time.temporal.TemporalAdjusters;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@Service
@Profile("!bootstrap")
public class PerformanceServiceImpl implements PerformanceService {
    private final PerformanceRepository repository;
    private final DashboardRepository dashboard;
    private final TenantContext tenant;
    private final Clock clock;

    public PerformanceServiceImpl(PerformanceRepository repository, DashboardRepository dashboard,
                                  TenantContext tenant, Clock clock) {
        this.repository = repository;
        this.dashboard = dashboard;
        this.tenant = tenant;
        this.clock = clock;
    }

    @Override
    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public Performance me(String period, LocalDate date) {
        var user = tenant.identity();
        var zone = ZoneId.of(dashboard.zone(user.organizationId()));
        var now = clock.instant();
        if (date == null) date = now.atZone(zone).toLocalDate();
        LocalDate first = switch (period) {
            case "day" -> date;
            case "week" -> date.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
            case "month" -> date.withDayOfMonth(1);
            default -> throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        };
        LocalDate after = switch (period) {
            case "day" -> first.plusDays(1);
            case "week" -> first.plusWeeks(1);
            default -> first.plusMonths(1);
        };
        boolean hourly = period.equals("day");
        var start = first.atStartOfDay(zone).toInstant();
        var end = after.atStartOfDay(zone).toInstant();
        var data = repository.summary(user.organizationId(), user.userId(), start, end, now, zone.getId(), hourly);
        List<Point> series = new ArrayList<>();
        for (long i = 0; ; i++) {
            var point = hourly ? start.plusSeconds(i * 3600).atZone(zone) : first.plusDays(i).atStartOfDay(zone);
            if (!point.toInstant().isBefore(end)) break;
            series.add(new Point(point.toOffsetDateTime(),
                    point.toInstant().isAfter(now) ? null : data.buckets().getOrDefault(i, 0L)));
        }
        var t = data.tasks();
        var d = data.decisions();
        long total = count(t,"total"), completed = count(t,"completed"), closed = count(t,"closed");
        long approved = count(d,"approved"), returned = count(d,"returned"), reviews = approved + returned;
        long revisions = count(d,"revisions");
        var workload = new Workload(count(t,"pending"), count(t,"overdue"), count(t,"awaiting"), count(t,"correction"));
        long crmApproved = count(d,"crm_approved"), crmReturned = count(d,"crm_returned");
        var decisions = new Decisions(approved, returned, count(d,"returned_tasks"), revisions,
                d.get("wait_ms") instanceof Number wait ? wait.doubleValue() : null, count(d,"samples"),
                crmApproved, crmReturned, approved - crmApproved, returned - crmReturned);
        return new Performance(period, date, zone.getId(), start, end, now, "CURRENT_SYNCED_CRM_ASSIGNMENTS",
                total + completed + closed + reviews + revisions == 0, total, completed, closed,
                count(t,"cancelled"), completed - count(t,"dated"), workload,
                rate(count(t,"converted"), total), rate(count(t,"timely"), count(t,"dated")),
                rate(approved, reviews), rate(returned, reviews), decisions,
                duration(t,"work"), duration(t,"maintenance"), duration(t,"intervention"), series);
    }

    private static long count(Map<String,Object> row, String key) {
        return ((Number) row.get(key)).longValue();
    }

    private static Rate rate(long n, long denominator) {
        return new Rate(n, denominator, denominator == 0 ? null : 100.0 * n / denominator);
    }

    private static DurationStats duration(Map<String,Object> row, String type) {
        long samples = count(row, type + "_count");
        var sum = (BigDecimal) row.get(type + "_ms");
        return new DurationStats(samples, sum, samples == 0 ? null : sum.doubleValue() / samples);
    }
}
