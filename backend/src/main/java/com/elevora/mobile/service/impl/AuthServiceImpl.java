package com.elevora.mobile.service.impl;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.dto.request.LoginRequest;
import com.elevora.mobile.dto.request.ChangePasswordRequest;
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
import java.nio.charset.StandardCharsets;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import java.time.DateTimeException;
import java.time.Instant;
import java.time.ZoneId;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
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
    private final DashboardRepository dashboard;
    private final MobileUserRepository users;
    private final PasswordEncoder passwords;

    public AuthServiceImpl(MobileDeviceRepository devices, MobileSessionRepository sessions,
                           MobileIdentityProvider identities, ProfileMapper profiles, TokenService tokens,
                           AuthProperties properties, Clock clock, DashboardRepository dashboard,
                           MobileUserRepository users, PasswordEncoder passwords) {
        this.devices = devices;
        this.sessions = sessions;
        this.identities = identities;
        this.profiles = profiles;
        this.tokens = tokens;
        this.properties = properties;
        this.clock = clock;
        this.dashboard = dashboard;
        this.users = users;
        this.passwords = passwords;
    }

    @Override
    @Transactional
    public TokenResponse login(LoginRequest request) {
        Identity identity = request.newPassword() == null && request.confirmation() == null
                ? identities.authenticate(request.email(), request.password())
                : identities.changeInitialPassword(request.email(), request.password(),
                        request.newPassword(), request.confirmation());
        MobileUser user = identity.user();
        long organizationId = user.organizationId();
        long userId = user.id();
        Instant now = clock.instant();
        user.recordLocalLogin(now);

        MobileDevice device = devices.findByOrganizationIdAndUserIdAndIdentifier(organizationId, userId, request.deviceId())
                .orElseGet(() -> new MobileDevice(organizationId, userId, request.deviceId()));
        device.recordLogin(request.deviceName(), request.platform(), now);
        long deviceId = devices.save(device).id();
        var session = new MobileSession(organizationId, userId, deviceId, now,
                identity.crmSessionVersion(), identity.crmPasswordVersion());
        TokenResponse response = issue(session, identity, now);
        sessions.save(session);
        sessions.purgeInactiveHistory(now);
        return response;
    }

    private static final class RefreshReuse extends AuthFailure {
        private RefreshReuse() {
            super(HttpStatus.UNAUTHORIZED);
        }
    }

    private static final class CrmSessionRevoked extends AuthFailure {
        private CrmSessionRevoked(HttpStatus status) {
            super(status);
        }
    }

    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW,
            noRollbackFor = {RefreshReuse.class, CrmSessionRevoked.class})
    public TokenResponse refresh(String token) {
        String hash = tokens.hashRefresh(token);
        MobileSession session = sessions.findByRefreshHash(hash).orElse(null);
        if (session == null || !hash.equals(session.refreshHash())) {
            // A separate statement sees the winning rotation after a concurrent lock wait.
            if (sessions.revokeByConsumedHash(hash, clock.instant()) == 1) {
                throw new RefreshReuse();
            }
            throw AuthFailure.unauthorized();
        }
        Identity access = checkCurrentAccess(session);
        sessions.recordConsumedHash(hash, session.id());
        // Access checks and history writes can outlast the remaining session lifetime.
        Instant now = clock.instant();
        if (!session.isActive(now)) {
            throw AuthFailure.unauthorized();
        }
        return issue(session, access, now);
    }

    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW, noRollbackFor = CrmSessionRevoked.class)
    public ProfileResponse verifyAccess(AccessIdentity identity) {
        MobileSession session = sessions.findByIdAndOrganizationIdAndUserId(
                identity.sessionId(), identity.organizationId(), identity.userId()).orElseThrow(AuthFailure::unauthorized);
        return profiles.toResponse(verifiedIdentity(session, identity));
    }

    private Identity verifiedIdentity(MobileSession session, AccessIdentity identity) {
        var access = checkCurrentAccess(session);
        if (access.role() != identity.role()) {
            throw AuthFailure.unauthorized();
        }
        return access;
    }

    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW, noRollbackFor = CrmSessionRevoked.class)
    public PersonnelProfileResponse currentProfile(AccessIdentity identity) {
        var session = sessions.findByIdAndOrganizationIdAndUserId(
                identity.sessionId(), identity.organizationId(), identity.userId()).orElseThrow(AuthFailure::unauthorized);
        var access = verifiedIdentity(session, identity);
        String timeZone = access.organization().timeZone();
        if (timeZone == null || timeZone.isBlank()) {
            return profiles.toPersonnelResponse(access, null);
        }
        ZoneId zone;
        try {
            zone = ZoneId.of(timeZone);
        } catch (DateTimeException invalidZone) {
            return profiles.toPersonnelResponse(access, null);
        }
        var first = clock.instant().atZone(zone).toLocalDate().withDayOfMonth(1);
        var counts = dashboard.monthlyCompletions(identity.organizationId(), identity.userId(),
                first.atStartOfDay(zone).toInstant(), first.plusMonths(1).atStartOfDay(zone).toInstant());
        return profiles.toPersonnelResponse(access, counts);
    }

    @Override
    @Transactional(readOnly = true)
    public SessionInfoResponse currentSession(AccessIdentity identity) {
        var session = sessions.findByIdAndOrganizationIdAndUserId(
                identity.sessionId(), identity.organizationId(), identity.userId())
                .filter(s -> s.isActive(clock.instant())).orElseThrow(AuthFailure::unauthorized);
        var device = devices.findByOrganizationIdAndUserIdAndId(
                identity.organizationId(), identity.userId(), session.deviceId())
                .filter(MobileDevice::active).orElseThrow(AuthFailure::forbidden);
        return new SessionInfoResponse(session.createdAt(), session.lastSeenAt(), session.expiresAt(),
                device.name(), device.platform(), device.osVersion(), device.appVersion());
    }

    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW, noRollbackFor = CrmSessionRevoked.class)
    public void changePassword(AccessIdentity identity, ChangePasswordRequest request) {
        String current = request.currentPassword();
        String next = request.newPassword();
        if (current.getBytes(StandardCharsets.UTF_8).length > 72
                || next.getBytes(StandardCharsets.UTF_8).length > 72 || current.equals(next)) {
            throw new AuthFailure(HttpStatus.BAD_REQUEST);
        }
        // Serialize with local login before locking the session and revoking all rotations.
        var user = users.lockForPasswordChange(identity.organizationId(), identity.userId())
                .orElseThrow(AuthFailure::unauthorized);
        var session = sessions.lock(identity.sessionId(), identity.organizationId(), identity.userId())
                .orElseThrow(AuthFailure::unauthorized);
        if (checkCurrentAccess(session).role() != identity.role()) throw AuthFailure.unauthorized();
        if (!passwords.matches(current, user.passwordHash())) {
            throw new AuthFailure(HttpStatus.CONFLICT);
        }
        var hash = passwords.encode(next);
        var now = clock.instant();
        user.changePasswordHash(hash, now);
        sessions.revokeAfterPasswordChange(identity.organizationId(), identity.userId(), now);
    }

    @Override
    @Transactional
    public void logout(AccessIdentity identity) {
        MobileSession session = sessions.lock(identity.sessionId(), identity.organizationId(), identity.userId())
                .orElseThrow(AuthFailure::unauthorized);
        Instant now = clock.instant();
        // A signed, scoped logout is idempotent. Preserve any earlier revocation reason.
        if (session.isActive(now)) session.revoke(now);
    }

    private Identity checkCurrentAccess(MobileSession session) {
        if (!session.isActive(clock.instant())) {
            throw AuthFailure.unauthorized();
        }
        if (devices.findByOrganizationIdAndUserIdAndId(session.organizationId(), session.userId(), session.deviceId())
                .filter(MobileDevice::active).isEmpty()) {
            throw AuthFailure.forbidden();
        }
        Identity current;
        try {
            current = identities.currentAccess(session.organizationId(), session.userId());
        } catch (AuthFailure failure) {
            if (!session.hasCrmVersions() || failure.status() != HttpStatus.FORBIDDEN) {
                throw failure;
            }
            sessions.revokeCrmSession(session.id(), clock.instant());
            throw new CrmSessionRevoked(HttpStatus.FORBIDDEN);
        }
        if (!session.matchesVersions(current.crmSessionVersion(), current.crmPasswordVersion())) {
            sessions.revokeCrmSession(session.id(), clock.instant());
            throw new CrmSessionRevoked(HttpStatus.UNAUTHORIZED);
        }
        return current;
    }

    private TokenResponse issue(MobileSession session, Identity profile, Instant now) {
        var identity = new AccessIdentity(session.userId(), session.organizationId(), profile.role(), session.id());
        String refreshToken = tokens.newRefreshToken();
        session.rotate(tokens.hashRefresh(refreshToken), now, now.plus(properties.refreshTtl()));
        return new TokenResponse(tokens.issue(identity, now), refreshToken, "Bearer",
                properties.accessTtl().toSeconds(), profiles.toResponse(profile), tokens.issueLogout(identity, now));
    }
}
