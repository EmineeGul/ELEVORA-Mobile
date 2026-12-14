package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.MaintenanceDraft;
import com.elevora.mobile.dto.response.MaintenanceOperation;
import com.elevora.mobile.service.MaintenanceService;
import jakarta.validation.Valid;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks/{taskId}/maintenance")
public class MaintenanceController {
    private final MaintenanceService service;

    public MaintenanceController(MaintenanceService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<MaintenanceOperation> open(@PathVariable long taskId) {
        return response(service.open(taskId));
    }

    @GetMapping
    public ResponseEntity<MaintenanceOperation> read(@PathVariable long taskId) {
        return response(service.read(taskId));
    }

    @PutMapping("/draft")
    public ResponseEntity<MaintenanceOperation> save(@PathVariable long taskId, @Valid @RequestBody MaintenanceDraft draft) {
        return response(service.save(taskId, draft));
    }

    @GetMapping("/readiness")
    public ResponseEntity<MaintenanceOperation.Readiness> readiness(@PathVariable long taskId) {
        return response(service.readiness(taskId));
    }

    private static <T> ResponseEntity<T> response(T body) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(body);
    }
}
