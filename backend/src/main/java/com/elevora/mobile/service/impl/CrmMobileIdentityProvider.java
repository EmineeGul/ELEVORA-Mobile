package com.elevora.mobile.service.impl;

import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.repository.MobileUserRepository;
import com.elevora.mobile.repository.OrganizationRepository;
import com.elevora.mobile.service.CrmAuthenticationClient;
import com.elevora.mobile.service.MobileIdentityProvider;
import com.elevora.mobile.validation.CrmIdentityValidator;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

@Service
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class CrmMobileIdentityProvider implements MobileIdentityProvider {
    private final CrmAuthenticationClient client;
    private final CrmIdentityMappingService mapping;
    private final CrmIdentityValidator validator;
    private final MobileUserRepository users;
    private final OrganizationRepository organizations;

    public CrmMobileIdentityProvider(CrmAuthenticationClient client, CrmIdentityMappingService mapping,
                                     CrmIdentityValidator validator, MobileUserRepository users,
                                     OrganizationRepository organizations) {
        this.client = client;
        this.mapping = mapping;
        this.validator = validator;
        this.users = users;
        this.organizations = organizations;
    }

    @Override
    public Identity authenticate(String email, String password) {
        return mapping.mapLogin(client.authenticate(email, password));
    }

    @Override
    public Identity changeInitialPassword(String email, String password, String newPassword, String confirmation) {
        return mapping.mapLogin(client.changeInitialPassword(email, password, newPassword, confirmation));
    }

    @Override
    public Identity currentAccess(long organizationId, long userId) {
        var user = users.findByOrganizationIdAndId(organizationId, userId)
                .orElseThrow(AuthFailure::unauthorized);
        if (!user.active() || !user.mobileEnabled() || user.passwordHash() != null
                || user.crmId() == null || user.crmId() <= 0 || user.crmVersion() == null) {
            throw AuthFailure.forbidden();
        }
        var organization = organizations.findById(organizationId)
                .orElseThrow(AuthFailure::forbidden);
        if (!organization.active() || organization.crmId() == null || organization.crmId() <= 0) {
            throw AuthFailure.forbidden();
        }

        var crm = client.currentAccess(organization.crmId(), user.crmId());
        var role = validator.requireMobileAccess(crm);
        if (role != MobileRole.FIELD_PERSONNEL || !organization.crmId().equals(crm.crmOrganizationId())
                || !user.crmId().equals(crm.crmUserId()) || !user.crmVersion().equals(crm.sessionVersion())) {
            throw AuthFailure.forbidden();
        }
        return new Identity(user, organization, role);
    }
}
