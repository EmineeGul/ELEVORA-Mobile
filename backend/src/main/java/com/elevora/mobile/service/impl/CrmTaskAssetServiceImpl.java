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
    public Labels labels(java.util.List<Long> tasks) {
        var ids = tasks.stream().filter(id -> id != null && id > 0).distinct().toList();
        var result = new java.util.HashMap<Long, Label>();
        var principal = tenant.identity();
        if (ids.isEmpty() || principal.role() != MobileRole.FIELD_PERSONNEL) return new Labels(result);
        try {
            var identity = identities.currentAccess(principal.organizationId(), principal.userId());
            if (identity.role() != MobileRole.FIELD_PERSONNEL) return new Labels(result);
            long org = identity.organization().crmId();
            long user = identity.user().crmId();
            for (int i = 0; i < ids.size(); i += 500) {
                var batch = ids.subList(i, Math.min(i + 500, ids.size()));
                for (var label : client.labels(org, user, batch, identity.user().crmVersion())) {
                    if (label.organization() == org && label.person() == user && batch.contains(label.task()))
                        result.put(label.task(), label);
                }
            }
        } catch (AuthFailure failure) {
            return new Labels(java.util.Map.of());
        }
        return new Labels(result);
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
