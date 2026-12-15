package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.MaterialCommand;
import com.elevora.mobile.service.MaterialService;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks/{task}/materials")
public class MaterialController {
    private final MaterialService service;
    public MaterialController(MaterialService service) { this.service = service; }

    @GetMapping
    public Map<String,Object> list(@PathVariable long task) { return service.list(task); }

    @PutMapping
    public Map<String,Object> save(@PathVariable long task, @RequestBody MaterialCommand command) {
        return service.save(task,command);
    }
}
