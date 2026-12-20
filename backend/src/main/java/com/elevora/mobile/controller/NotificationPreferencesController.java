package com.elevora.mobile.controller;

import com.elevora.mobile.service.WorkflowService;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/notification-preferences/approvals")
public class NotificationPreferencesController {
    private final WorkflowService workflow;

    public NotificationPreferencesController(WorkflowService workflow) {
        this.workflow = workflow;
    }

    @GetMapping
    public ResponseEntity<Map<String, Boolean>> get() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                .body(Map.of("enabled", workflow.approvalNotifications()));
    }

    @PutMapping
    public ResponseEntity<Void> update(@RequestBody Map<String, Object> input) {
        if (input.size() != 1 || !(input.get("enabled") instanceof Boolean enabled)) {
            return ResponseEntity.badRequest().build();
        }
        workflow.saveApprovalNotifications(enabled);
        return ResponseEntity.noContent().cacheControl(CacheControl.noStore()).build();
    }
}
