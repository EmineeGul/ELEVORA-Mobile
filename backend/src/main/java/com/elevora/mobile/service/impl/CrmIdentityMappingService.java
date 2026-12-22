package com.elevora.mobile.service.impl;

import com.elevora.mobile.entity.MobileUser;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.repository.MobileUserRepository;
import com.elevora.mobile.repository.OrganizationRepository;
import com.elevora.mobile.service.CrmAuthenticationClient;
import com.elevora.mobile.service.MobileIdentityProvider;
import com.elevora.mobile.validation.CrmIdentityValidator;
import java.time.Clock;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("!bootstrap")
public class CrmIdentityMappingService {
    private final CrmIdentityValidator validator;
    private final OrganizationRepository organizations;
    private final MobileUserRepository users;
    private final Clock clock;

    public CrmIdentityMappingService(CrmIdentityValidator validator, OrganizationRepository organizations,
                                     MobileUserRepository users, Clock clock) {
        this.validator = validator;
        this.organizations = organizations;
        this.users = users;
        this.clock = clock;
    }

    @Transactional
    public MobileIdentityProvider.Identity mapLogin(CrmAuthenticationClient.Identity crm) {
        return map(crm, true);
    }

    @Transactional
    public MobileIdentityProvider.Identity mapAssignment(CrmAuthenticationClient.Identity crm) {
        return map(crm, false);
    }

    private MobileIdentityProvider.Identity map(CrmAuthenticationClient.Identity crm, boolean login) {
        MobileRole role = login ? validator.requireSessionAccess(crm) : validator.requireMobileAccess(crm);
        if (role != MobileRole.FIELD_PERSONNEL) {
            throw AuthFailure.forbidden();
        }

        // The PostgreSQL upsert locks this organization's row until commit.
        // Keep the user lookup after it so concurrent first logins serialize.
        organizations.synchronize(crm.crmOrganizationId(), crm.organizationName(), crm.timeZone());
        var organization = organizations.findByCrmId(crm.crmOrganizationId())
                .orElseThrow(AuthFailure::unavailable);
        var user = users.findByOrganizationIdAndCrmId(organization.id(), crm.crmUserId())
                .orElseGet(() -> new MobileUser(organization.id(), crm.crmUserId()));
        if (user.passwordHash() != null) {
            throw AuthFailure.forbidden();
        }

        if (login) {
            user.recordLogin(crm.firstName(), crm.lastName(), crm.email(), crm.sessionVersion(), clock.instant());
        } else if (user.id() == null) {
            user.synchronizeProfile(crm.firstName(), crm.lastName(), crm.email(), crm.sessionVersion(), clock.instant());
        } else if (!user.active() || !user.mobileEnabled()) {
            throw AuthFailure.forbidden();
        }
        var saved = users.saveAndFlush(user);
        return login ? new MobileIdentityProvider.Identity(saved, organization, role,
                crm.sessionVersion(), crm.passwordSessionVersion())
                : new MobileIdentityProvider.Identity(saved, organization, role);
    }
}
