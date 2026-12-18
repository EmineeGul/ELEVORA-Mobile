package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.ReportDraft;
import com.elevora.mobile.dto.response.ServiceReport;
import com.elevora.mobile.service.ReportService;
import jakarta.validation.Valid;
import org.springframework.context.annotation.Profile;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks/{id}/report")
public class ReportController {
    private final ReportService reports;
    public ReportController(ReportService reports) { this.reports = reports; }

    @GetMapping({"","/preview"})
    public ServiceReport read(@PathVariable long id) { return reports.read(id); }

    @GetMapping("/readiness")
    public ServiceReport.Readiness readiness(@PathVariable long id) { return reports.read(id).readiness(); }

    @PutMapping("/draft")
    public ServiceReport save(@PathVariable long id, @Valid @RequestBody ReportDraft draft) {
        return reports.save(id,draft);
    }
}
