package com.elevora.mobile.controller;

import com.elevora.mobile.dto.response.DashboardSummary;
import com.elevora.mobile.service.DashboardService;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@Profile("!bootstrap")
public class DashboardController {
    private final DashboardService dashboard;

    public DashboardController(DashboardService dashboard) {
        this.dashboard = dashboard;
    }

    @GetMapping("/api/dashboard/calendar-items")
    public ResponseEntity<List<DashboardSummary.CalendarItem>> calendarItems() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(dashboard.calendarItems());
    }

    @GetMapping("/api/dashboard/calendar-stats")
    public ResponseEntity<DashboardSummary.CalendarStats> calendarStats() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(dashboard.calendarStats());
    }

    @GetMapping("/api/dashboard/summary")
    public ResponseEntity<DashboardSummary> summary() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(dashboard.summary());
    }
}
