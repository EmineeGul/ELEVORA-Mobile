package com.elevora.mobile.service.impl;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.dto.request.LoginRequest;
import com.elevora.mobile.dto.response.*;
import com.elevora.mobile.entity.*;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.mapper.ProfileMapper;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.security.*;
import com.elevora.mobile.service.AuthService;
import com.elevora.mobile.service.CrmAuthenticationClient;
import com.elevora.mobile.service.CrmAuthenticationClient.Identity;
import com.elevora.mobile.validation.CrmIdentityValidator;
import java.time.Clock;
import java.time.Instant;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("!bootstrap")
public class AuthServiceImpl implements AuthService {
    private final OrganizationRepository organizations;
    private final MobileUserRepository users;
    private final RoleRepository roles;
    private final UserRoleRepository userRoles;
    private final MobileDeviceRepository devices;
    private final MobileSessionRepository sessions;
    private final CrmAuthenticationClient crm;
    private final CrmIdentityValidator validator;
    private final ProfileMapper profiles;
    private final TokenService tokens;
    private final AuthProperties properties;
    private final Clock clock;

    public AuthServiceImpl(OrganizationRepository organizations, MobileUserRepository users, RoleRepository roles,
                           UserRoleRepository userRoles, MobileDeviceRepository devices, MobileSessionRepository sessions,
                           CrmAuthenticationClient crm, CrmIdentityValidator validator,
                           ProfileMapper profiles, TokenService tokens, AuthProperties properties, Clock clock) {
        this.organizations = organizations;
        this.users = users;
        this.roles = roles;
        this.userRoles = userRoles;
        this.devices = devices;
        this.sessions = sessions;
        this.crm = crm;
        this.validator = validator;
        this.profiles = profiles;
        this.tokens = tokens;
        this.properties = properties;
        this.clock = clock;
    }

    @Override
    @Transactional
    public TokenResponse login(LoginRequest request) {
        Identity identity = crm.authenticate(request.email(), request.password());
        MobileRole role = validator.requireMobileAccess(identity);
        Role localRole = roles.findByCode(role.name()).orElseThrow(IllegalStateException::new);
        // The upsert serializes projection writes for this CRM organization.
        organizations.synchronize(identity.crmOrganizationId(), identity.organizationName(), identity.timeZone());
        long organizationId = organizations.findByCrmId(identity.crmOrganizationId()).orElseThrow().id();

        Instant now = clock.instant();
        MobileUser user = users.findByOrganizationIdAndCrmId(organizationId, identity.crmUserId())
                .orElseGet(() -> new MobileUser(organizationId, identity.crmUserId()));
        if (user.id() != null) {
            Long version = user.crmVersion();
            if (version != null && version > identity.sessionVersion()) {
                throw AuthFailure.unauthorized();
            }
            boolean sameRole = userRoles.findByOrganizationIdAndUserId(organizationId, user.id())
                    .map(assignment -> assignment.roleId().equals(localRole.id())).orElse(false);
            if (!identity.sessionVersion().equals(version) || !sameRole || !user.active() || !user.mobileEnabled()) {
                sessions.revokeForUser(organizationId, user.id(), now);
            }
        }
        user.recordLogin(identity.firstName(), identity.lastName(), identity.email(), identity.sessionVersion(), now);
        long userId = users.saveAndFlush(user).id();
        userRoles.assign(organizationId, userId, localRole.id());
        MobileDevice device = devices.findByOrganizationIdAndUserIdAndIdentifier(organizationId, userId, request.deviceId())
                .orElseGet(() -> new MobileDevice(organizationId, userId, request.deviceId()));
        device.recordLogin(request.deviceName(), request.platform(), now);
        long deviceId = devices.save(device).id();

        var session = new MobileSession(organizationId, userId, deviceId, now);
        TokenResponse response = issue(session, role, identity, now);
        sessions.save(session);
        return response;
    }

    @Override
    @Transactional
    public TokenResponse refresh(String token) {
        MobileSession session = sessions.findByRefreshHash(tokens.hashRefresh(token)).orElseThrow(AuthFailure::unauthorized);
        CheckedAccess access = checkCurrentAccess(session);
        return issue(session, access.role(), access.crm(), clock.instant());
    }

    @Override
    @Transactional(readOnly = true)
    public ProfileResponse verifyAccess(AccessIdentity identity) {
        MobileSession session = sessions.findByIdAndOrganizationIdAndUserId(
                identity.sessionId(), identity.organizationId(), identity.userId()).orElseThrow(AuthFailure::unauthorized);
        CheckedAccess access = checkCurrentAccess(session);
        if (access.role() != identity.role()) {
            throw AuthFailure.unauthorized();
        }
        return profiles.toResponse(identity, access.crm());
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

    private CheckedAccess checkCurrentAccess(MobileSession session) {
        if (!session.isActive(clock.instant())) {
            throw AuthFailure.unauthorized();
        }
        Organization organization = organizations.findById(session.organizationId())
                .filter(Organization::active).orElseThrow(AuthFailure::forbidden);
        MobileUser user = users.findByOrganizationIdAndId(session.organizationId(), session.userId())
                .orElseThrow(AuthFailure::unauthorized);
        if (!user.active() || !user.mobileEnabled() || devices.findByOrganizationIdAndUserIdAndId(
                session.organizationId(), session.userId(), session.deviceId()).filter(MobileDevice::active).isEmpty()) {
            throw AuthFailure.forbidden();
        }
        Identity current = crm.currentAccess(organization.crmId(), user.crmId());
        MobileRole role = validator.requireMobileAccess(current);
        if (current.crmOrganizationId() != organization.crmId() || current.crmUserId() != user.crmId()) {
            throw AuthFailure.unavailable();
        }
        if (!current.sessionVersion().equals(user.crmVersion()) || !session.isActive(clock.instant())) {
            throw AuthFailure.unauthorized();
        }
        var assignment = userRoles.findByOrganizationIdAndUserId(session.organizationId(), session.userId())
                .flatMap(userRole -> roles.findById(userRole.roleId()));
        if (assignment.isEmpty() || !assignment.get().code().equals(role.name())) {
            throw AuthFailure.forbidden();
        }
        return new CheckedAccess(role, current);
    }

    private TokenResponse issue(MobileSession session, MobileRole role, Identity crmIdentity, Instant now) {
        var identity = new AccessIdentity(session.userId(), session.organizationId(), role, session.id());
        String refreshToken = tokens.newRefreshToken();
        session.rotate(tokens.hashRefresh(refreshToken), now, now.plus(properties.refreshTtl()));
        return new TokenResponse(tokens.issue(identity, now), refreshToken, "Bearer",
                properties.accessTtl().toSeconds(), profiles.toResponse(identity, crmIdentity));
    }

    private record CheckedAccess(MobileRole role, Identity crm) {}
}
