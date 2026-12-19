package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.DeliveryRequest;
import com.elevora.mobile.dto.response.Delivery;
import com.elevora.mobile.service.DeliveryService;
import com.elevora.mobile.service.DeliveryService.Action;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks/{id}/delivery")
public class DeliveryController {
    private final DeliveryService service;
    public DeliveryController(DeliveryService service) { this.service=service; }

    @GetMapping({"","/readiness"})
    public Delivery read(@PathVariable long id) { return service.read(id); }

    @PutMapping("/draft")
    public Delivery draft(@PathVariable long id, @Valid @RequestBody DeliveryRequest input) {
        return service.save(id,input,Action.DRAFT);
    }

    @PostMapping("/signature")
    public Delivery sign(@PathVariable long id, @Valid @RequestBody DeliveryRequest input) {
        return service.save(id,input,Action.SIGNED);
    }

    @PostMapping("/unsigned")
    public Delivery unsigned(@PathVariable long id, @Valid @RequestBody DeliveryRequest input) {
        return service.save(id,input,Action.UNSIGNED);
    }

    @GetMapping("/signatures/{signatureId}/image")
    public ResponseEntity<Map<String,byte[]>> image(@PathVariable long id, @PathVariable long signatureId) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(Map.of("png",service.image(id,signatureId)));
    }
}
