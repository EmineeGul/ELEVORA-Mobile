package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.FaultServiceDraft;
import com.elevora.mobile.dto.response.FaultServiceOperation;
import com.elevora.mobile.service.FaultService;
import jakarta.validation.Valid;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks/{taskId}/fault-service")
public class FaultServiceController {
    private final FaultService service;

    public FaultServiceController(FaultService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<FaultServiceOperation> open(@PathVariable long taskId) {
        return response(service.open(taskId));
    }

    @GetMapping
    public ResponseEntity<FaultServiceOperation> read(@PathVariable long taskId) {
        return response(service.read(taskId));
    }

    @PutMapping("/draft")
    public ResponseEntity<FaultServiceOperation> save(@PathVariable long taskId, @Valid @RequestBody FaultServiceDraft draft) {
        return response(service.save(taskId, draft));
    }

    @GetMapping("/readiness")
    public ResponseEntity<FaultServiceOperation.Readiness> readiness(@PathVariable long taskId) {
        return response(service.readiness(taskId));
    }

    private static <T> ResponseEntity<T> response(T body) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(body);
    }
}
