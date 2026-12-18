package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.Revision;
import com.elevora.mobile.dto.request.Submission;
import com.elevora.mobile.dto.response.Approval;
import com.elevora.mobile.dto.response.TaskDetail;
import com.elevora.mobile.service.WorkflowService;
import com.elevora.mobile.service.WorkflowService.Action;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks")
public class WorkflowController {
    private final WorkflowService workflow;

    public WorkflowController(WorkflowService workflow) { this.workflow = workflow; }

    @PostMapping("/{id}/submit")
    public TaskDetail submit(@PathVariable long id, @Valid @RequestBody Submission body) {
        return workflow.transition(id, Action.SUBMIT, body.version());
    }

    @PostMapping("/{id}/pause")
    public TaskDetail pause(@PathVariable long id) { return workflow.transition(id, Action.PAUSE, null); }

    @PostMapping("/{id}/resume")
    public TaskDetail resume(@PathVariable long id) { return workflow.transition(id, Action.RESUME, null); }

    @PostMapping("/{id}/revision/start")
    public TaskDetail revise(@PathVariable long id) { return workflow.transition(id, Action.REVISE, null); }

    @GetMapping("/approvals")
    public ResponseEntity<List<Approval>> pending() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(workflow.pending());
    }

    @PostMapping("/approvals/{id}/approve")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void approve(@PathVariable long id) { workflow.decide(id, null); }

    @PostMapping("/approvals/{id}/revision")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void revision(@PathVariable long id, @Valid @RequestBody Revision request) {
        workflow.decide(id, request.explanation());
    }
}
