package com.elevora.mobile.controller;

import com.elevora.mobile.dto.response.DashboardSummary;
import com.elevora.mobile.service.DashboardService;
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

    @GetMapping("/api/dashboard/summary")
    public ResponseEntity<DashboardSummary> summary() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(dashboard.summary());
    }
}
