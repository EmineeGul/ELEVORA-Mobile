package com.elevora.mobile.security;

import com.elevora.mobile.exception.AuthFailure;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;

@Component("tenantContext")
public class TenantContext {
    public AccessIdentity identity() {
        var authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated()
                || !(authentication.getPrincipal() instanceof AccessIdentity identity)) {
            throw AuthFailure.unauthorized();
        }
        return identity;
    }

    public long organizationId() {
        return identity().organizationId();
    }

    public boolean owns(long organizationId) {
        return organizationId() == organizationId;
    }
}
