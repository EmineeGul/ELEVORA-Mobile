package com.elevora.mobile.service.impl;

import com.elevora.mobile.entity.MobileUser;
import com.elevora.mobile.entity.Organization;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.service.MobileIdentityProvider;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "local", matchIfMissing = true)
public class LocalMobileIdentityProvider implements MobileIdentityProvider {
    private final MobileUserRepository users;
    private final OrganizationRepository organizations;
    private final UserRoleRepository assignments;
    private final RoleRepository roles;
    private final PasswordEncoder passwords;
    private final String missingUserHash;

    public LocalMobileIdentityProvider(MobileUserRepository users, OrganizationRepository organizations,
                                       UserRoleRepository assignments, RoleRepository roles, PasswordEncoder passwords) {
        this.users = users;
        this.organizations = organizations;
        this.assignments = assignments;
        this.roles = roles;
        this.passwords = passwords;
        missingUserHash = passwords.encode(UUID.randomUUID().toString());
    }

    @Override
    public Identity authenticate(String email, String password) {
        var user = users.lockLocalByEmail(email);
        if (password.getBytes(StandardCharsets.UTF_8).length > 72
                || !passwords.matches(password, user.map(MobileUser::passwordHash).orElse(missingUserHash))) {
            throw AuthFailure.unauthorized();
        }
        return requireAccess(user.orElseThrow(AuthFailure::unauthorized));
    }

    @Override
    public Identity currentAccess(long organizationId, long userId) {
        return requireAccess(users.findByOrganizationIdAndId(organizationId, userId)
                .orElseThrow(AuthFailure::unauthorized));
    }

    private Identity requireAccess(MobileUser user) {
        if (user.passwordHash() == null || !user.active() || !user.mobileEnabled()) {
            throw AuthFailure.forbidden();
        }
        Organization organization = organizations.findById(user.organizationId())
                .filter(Organization::active).orElseThrow(AuthFailure::forbidden);
        MobileRole role = assignments.findByOrganizationIdAndUserId(organization.id(), user.id())
                .flatMap(assignment -> roles.findById(assignment.roleId()))
                .map(assignment -> MobileRole.valueOf(assignment.code())).orElseThrow(AuthFailure::forbidden);
        return new Identity(user, organization, role);
    }
}
