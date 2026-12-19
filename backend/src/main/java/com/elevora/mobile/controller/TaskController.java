package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.TaskQuery;
import com.elevora.mobile.dto.response.CalendarTask;
import com.elevora.mobile.dto.response.TaskPage;
import com.elevora.mobile.dto.response.TaskDetail;
import com.elevora.mobile.service.TaskService;
import java.time.LocalDate;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.JsonNode;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks")
public class TaskController {
    private final TaskService tasks;

    public TaskController(TaskService tasks) {
        this.tasks = tasks;
    }

    @GetMapping
    public ResponseEntity<TaskPage> list(@ModelAttribute TaskQuery query) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.list(query));
    }

    @GetMapping("/calendar")
    public ResponseEntity<List<CalendarTask>> calendar(
            @RequestParam("startDate") @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam("endDate") @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.calendar(startDate, endDate));
    }

    @GetMapping("/field-operations")
    public ResponseEntity<TaskPage> assignedFaultOperations(@RequestParam(defaultValue = "0") int page) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.assignedFaultOperations(page));
    }

    @GetMapping("/field-operations/{taskId}")
    public ResponseEntity<TaskDetail> assignedFaultDetail(@PathVariable long taskId) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.assignedFaultDetail(taskId));
    }

    @PostMapping("/field-operations/{taskId}/start")
    public ResponseEntity<TaskDetail> startAssignedFault(@PathVariable long taskId,
            @RequestBody(required = false) JsonNode body) {
        if (body != null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.startAssignedFault(taskId));
    }

    @GetMapping("/field-operations/{taskId}/history")
    public ResponseEntity<TaskDetail.HistoryPage> assignedFaultHistory(@PathVariable long taskId,
            @RequestParam(defaultValue = "0") int page) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.assignedFaultHistory(taskId, page));
    }

    @GetMapping("/customers")
    public ResponseEntity<List<Long>> customers(@RequestParam(defaultValue = "") String search) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.customers(search));
    }

    @GetMapping("/{taskId}")
    public ResponseEntity<TaskDetail> detail(@PathVariable long taskId) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.detail(taskId));
    }

    @PostMapping("/{taskId}/start")
    public ResponseEntity<TaskDetail> start(@PathVariable long taskId,
            @RequestBody(required = false) JsonNode body) {
        if (body != null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.start(taskId));
    }

    @GetMapping("/{taskId}/history")
    public ResponseEntity<TaskDetail.HistoryPage> history(@PathVariable long taskId,
            @RequestParam(defaultValue = "0") int page) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(tasks.history(taskId, page));
    }
}
