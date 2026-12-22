package com.elevora.mobile.service.impl;

import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.CrmTaskAssetService;
import com.elevora.mobile.service.MobileIdentityProvider;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

@Service
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class CrmTaskAssetServiceImpl implements CrmTaskAssetService {
    private final TenantContext tenant;
    private final MobileIdentityProvider identities;
    private final RestCrmAuthenticationClient client;

    public CrmTaskAssetServiceImpl(TenantContext tenant, MobileIdentityProvider identities,
                                   RestCrmAuthenticationClient client) {
        this.tenant = tenant;
        this.identities = identities;
        this.client = client;
    }

    @Override
    public Assets assignedTaskAssets(long crmTaskId) {
        var principal = tenant.identity();
        if (principal.role() != MobileRole.FIELD_PERSONNEL || crmTaskId <= 0) {
            throw AuthFailure.forbidden();
        }
        var identity = identities.currentAccess(principal.organizationId(), principal.userId());
        if (identity.role() != MobileRole.FIELD_PERSONNEL) {
            throw AuthFailure.forbidden();
        }
        long organization = identity.organization().crmId();
        long user = identity.user().crmId();
        var assets = client.assignedTaskAssets(organization, user, crmTaskId, identity.user().crmVersion());
        if (assets.crmOrganizationId() != organization || assets.crmUserId() != user
                || assets.crmTaskId() != crmTaskId || assets.crmCustomerId() <= 0
                || (assets.crmElevatorId() != null && assets.crmElevatorId() <= 0)) {
            throw AuthFailure.forbidden();
        }
        return assets;
    }
}
