package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.NotificationQuery;
import com.elevora.mobile.dto.response.NotificationPage;
import com.elevora.mobile.service.NotificationService;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/notifications")
public class NotificationController {
    private final NotificationService service;

    public NotificationController(NotificationService service) {
        this.service = service;
    }

    @GetMapping
    public ResponseEntity<NotificationPage> list(@Valid @ModelAttribute NotificationQuery query) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.list(query));
    }

    @PutMapping("/read-all")
    public ResponseEntity<NotificationPage> markAllRead(@Valid @ModelAttribute NotificationQuery query) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.markAllRead(query));
    }

    @PutMapping("/{id}/read")
    public ResponseEntity<NotificationPage.ReadStatus> setRead(@PathVariable long id,
            @RequestBody Map<String, Object> body) {
        if (id < 1 || body.size() != 1 || !(body.get("read") instanceof Boolean read)) {
            return ResponseEntity.badRequest().build();
        }
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.setRead(id, read));
    }
}
