package com.elevora.mobile.service.impl;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.dto.request.LoginRequest;
import com.elevora.mobile.dto.response.*;
import com.elevora.mobile.entity.*;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.mapper.ProfileMapper;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.security.*;
import com.elevora.mobile.service.AuthService;
import com.elevora.mobile.service.MobileIdentityProvider;
import com.elevora.mobile.service.MobileIdentityProvider.Identity;
import java.time.Clock;
import java.time.Instant;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("!bootstrap")
public class AuthServiceImpl implements AuthService {
    private final MobileDeviceRepository devices;
    private final MobileSessionRepository sessions;
    private final MobileIdentityProvider identities;
    private final ProfileMapper profiles;
    private final TokenService tokens;
    private final AuthProperties properties;
    private final Clock clock;

    public AuthServiceImpl(MobileDeviceRepository devices, MobileSessionRepository sessions,
                           MobileIdentityProvider identities, ProfileMapper profiles, TokenService tokens,
                           AuthProperties properties, Clock clock) {
        this.devices = devices;
        this.sessions = sessions;
        this.identities = identities;
        this.profiles = profiles;
        this.tokens = tokens;
        this.properties = properties;
        this.clock = clock;
    }

    @Override
    @Transactional
    public TokenResponse login(LoginRequest request) {
        Identity identity = identities.authenticate(request.email(), request.password());
        MobileUser user = identity.user();
        long organizationId = user.organizationId();
        long userId = user.id();
        Instant now = clock.instant();
        user.recordLocalLogin(now);

        MobileDevice device = devices.findByOrganizationIdAndUserIdAndIdentifier(organizationId, userId, request.deviceId())
                .orElseGet(() -> new MobileDevice(organizationId, userId, request.deviceId()));
        device.recordLogin(request.deviceName(), request.platform(), now);
        long deviceId = devices.save(device).id();
        var session = new MobileSession(organizationId, userId, deviceId, now);
        TokenResponse response = issue(session, identity, now);
        sessions.save(session);
        return response;
    }

    @Override
    @Transactional
    public TokenResponse refresh(String token) {
        String hash = tokens.hashRefresh(token);
        MobileSession session = sessions.findByRefreshHash(hash).orElseThrow(AuthFailure::unauthorized);
        if (!hash.equals(session.refreshHash())) {
            throw AuthFailure.unauthorized();
        }
        return issue(session, checkCurrentAccess(session), clock.instant());
    }

    @Override
    @Transactional(readOnly = true)
    public ProfileResponse verifyAccess(AccessIdentity identity) {
        MobileSession session = sessions.findByIdAndOrganizationIdAndUserId(
                identity.sessionId(), identity.organizationId(), identity.userId()).orElseThrow(AuthFailure::unauthorized);
        Identity access = checkCurrentAccess(session);
        if (access.role() != identity.role()) {
            throw AuthFailure.unauthorized();
        }
        return profiles.toResponse(access);
    }

    @Override
    @Transactional
    public void logout(AccessIdentity identity) {
        MobileSession session = sessions.lock(identity.sessionId(), identity.organizationId(), identity.userId())
                .orElseThrow(AuthFailure::unauthorized);
        Instant now = clock.instant();
        if (!session.isActive(now)) {
            throw AuthFailure.unauthorized();
        }
        session.revoke(now);
    }

    private Identity checkCurrentAccess(MobileSession session) {
        if (!session.isActive(clock.instant())) {
            throw AuthFailure.unauthorized();
        }
        if (devices.findByOrganizationIdAndUserIdAndId(session.organizationId(), session.userId(), session.deviceId())
                .filter(MobileDevice::active).isEmpty()) {
            throw AuthFailure.forbidden();
        }
        return identities.currentAccess(session.organizationId(), session.userId());
    }

    private TokenResponse issue(MobileSession session, Identity profile, Instant now) {
        var identity = new AccessIdentity(session.userId(), session.organizationId(), profile.role(), session.id());
        String refreshToken = tokens.newRefreshToken();
        session.rotate(tokens.hashRefresh(refreshToken), now, now.plus(properties.refreshTtl()));
        return new TokenResponse(tokens.issue(identity, now), refreshToken, "Bearer",
                properties.accessTtl().toSeconds(), profiles.toResponse(profile));
    }
}
