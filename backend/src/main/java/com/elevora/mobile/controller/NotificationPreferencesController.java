package com.elevora.mobile.controller;

import com.elevora.mobile.service.WorkflowService;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/notification-preferences")
public class NotificationPreferencesController {
    private final WorkflowService workflow;

    public NotificationPreferencesController(WorkflowService workflow) {
        this.workflow = workflow;
    }

    @GetMapping
    public ResponseEntity<Map<String, Boolean>> categories() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(workflow.categories());
    }

    @PutMapping
    public ResponseEntity<Void> category(@RequestBody Map<String, Object> input) {
        if (input.size() != 1) return ResponseEntity.badRequest().build();
        var entry = input.entrySet().iterator().next();
        if (!java.util.Set.of("tasks","maintenance").contains(entry.getKey())
                || !(entry.getValue() instanceof Boolean enabled)) return ResponseEntity.badRequest().build();
        workflow.saveCategory(entry.getKey(), enabled);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/approvals")
    public ResponseEntity<Map<String, Boolean>> get() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                .body(Map.of("enabled", workflow.approvalNotifications()));
    }

    @PutMapping("/approvals")
    public ResponseEntity<Void> update(@RequestBody Map<String, Object> input) {
        if (input.size() != 1 || !(input.get("enabled") instanceof Boolean enabled)) {
            return ResponseEntity.badRequest().build();
        }
        workflow.saveApprovalNotifications(enabled);
        return ResponseEntity.noContent().cacheControl(CacheControl.noStore()).build();
    }
}
