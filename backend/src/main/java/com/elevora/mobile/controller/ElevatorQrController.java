package com.elevora.mobile.controller;

import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.service.ElevatorQrService;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class ElevatorQrController {
    private final ElevatorQrService service;

    public ElevatorQrController(ElevatorQrService service) {
        this.service = service;
    }

    public record Request(String code) {
        @Override public String toString() { return "QrRequest"; }
    }

    @PostMapping("/api/elevators/resolve-qr")
    public ResponseEntity<ElevatorQrService.Target> resolve(@RequestBody Request request) {
        try {
            return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.resolve(request.code()));
        } catch (AuthFailure failure) {
            return ResponseEntity.status(failure.status()).build();
        }
    }
}
