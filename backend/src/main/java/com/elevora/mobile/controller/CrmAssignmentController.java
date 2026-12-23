package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.CrmAssignmentReference;
import com.elevora.mobile.service.CrmAssignmentService;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class CrmAssignmentController {
    private final CrmAssignmentService assignments;
    private final com.elevora.mobile.service.TaskService tasks;

    public CrmAssignmentController(CrmAssignmentService assignments, com.elevora.mobile.service.TaskService tasks) {
        this.assignments = assignments;
        this.tasks = tasks;
    }

    public record AcceptRequest(Long version) {}

    @PostMapping("/api/tasks/{taskId}/accept")
    public org.springframework.http.ResponseEntity<com.elevora.mobile.dto.response.TaskDetail> accept(
            @PathVariable long taskId, @RequestBody AcceptRequest request) {
        if (request.version() == null || request.version() < 0) {
            throw new org.springframework.web.server.ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
        assignments.accept(taskId, request.version());
        return org.springframework.http.ResponseEntity.ok().cacheControl(org.springframework.http.CacheControl.noStore())
                .body(tasks.detail(taskId));
    }

    @PostMapping("/internal/crm/task-assignments")
    public org.springframework.http.ResponseEntity<Void> receive(@RequestBody CrmAssignmentReference reference) {
        assignments.receive(reference);
        var response = org.springframework.http.ResponseEntity.noContent();
        if (reference.cancellationVersion() != null) {
            response.header("X-Cancellation-Version", reference.cancellationVersion().toString());
        } else if (reference.editVersion() != null) {
            response.header("X-Edit-Version", reference.editVersion().toString());
        }
        return response.build();
    }
}
