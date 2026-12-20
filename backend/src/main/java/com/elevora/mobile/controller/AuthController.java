package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.*;
import com.elevora.mobile.dto.response.*;
import com.elevora.mobile.security.LoginRateLimiter;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.AuthService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.context.annotation.Profile;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@Profile("!bootstrap")
public class AuthController {
    private final AuthService auth;
    private final TenantContext tenant;
    private final LoginRateLimiter rateLimiter;

    public AuthController(AuthService auth, TenantContext tenant, LoginRateLimiter rateLimiter) {
        this.auth = auth;
        this.tenant = tenant;
        this.rateLimiter = rateLimiter;
    }

    @PostMapping("/login")
    public ResponseEntity<TokenResponse> login(@Valid @RequestBody LoginRequest request, HttpServletRequest http) {
        rateLimiter.check(http.getRemoteAddr(), request.email());
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(auth.login(request));
    }

    @PostMapping("/refresh")
    public ResponseEntity<TokenResponse> refresh(@Valid @RequestBody RefreshRequest request) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(auth.refresh(request.refreshToken()));
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> logout() {
        auth.logout(tenant.identity());
        return ResponseEntity.noContent().cacheControl(CacheControl.noStore()).build();
    }

    @GetMapping("/session")
    public ResponseEntity<SessionInfoResponse> session() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(auth.currentSession(tenant.identity()));
    }

    @PostMapping("/password")
    public ResponseEntity<Void> changePassword(@Valid @RequestBody ChangePasswordRequest request,
                                                HttpServletRequest http) {
        var identity = tenant.identity();
        rateLimiter.check(http.getRemoteAddr(), "password:" + identity.organizationId() + ":" + identity.userId());
        auth.changePassword(identity, request);
        return ResponseEntity.noContent().cacheControl(CacheControl.noStore()).build();
    }

    @GetMapping("/me")
    public ResponseEntity<PersonnelProfileResponse> me() {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(auth.currentProfile(tenant.identity()));
    }
}
