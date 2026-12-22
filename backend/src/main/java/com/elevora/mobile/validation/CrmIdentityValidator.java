package com.elevora.mobile.validation;

import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.service.CrmAuthenticationClient.Identity;
import java.time.DateTimeException;
import java.time.ZoneId;
import org.springframework.stereotype.Component;

@Component
public class CrmIdentityValidator {
    public MobileRole requireSessionAccess(Identity identity) {
        MobileRole role = requireMobileAccess(identity);
        if (identity.passwordSessionVersion() == null || identity.passwordSessionVersion() < 0) {
            throw AuthFailure.unavailable();
        }
        return role;
    }

    public MobileRole requireMobileAccess(Identity identity) {
        if (identity == null || identity.organizationActive() == null || identity.userActive() == null
                || identity.mobileAllowed() == null || identity.role() == null) {
            throw AuthFailure.unavailable();
        }
        if (!identity.organizationActive() || !identity.userActive() || !identity.mobileAllowed()) {
            throw AuthFailure.forbidden();
        }
        MobileRole role;
        try {
            role = MobileRole.valueOf(identity.role());
        } catch (IllegalArgumentException ex) {
            throw AuthFailure.forbidden();
        }
        if (identity.crmOrganizationId() == null || identity.crmOrganizationId() <= 0
                || identity.crmUserId() == null || identity.crmUserId() <= 0
                || identity.sessionVersion() == null || identity.sessionVersion() < 0
                || invalid(identity.firstName(), 100) || invalid(identity.lastName(), 100)
                || invalid(identity.email(), 254) || invalid(identity.organizationName(), 240)
                || invalid(identity.timeZone(), 64)) {
            throw AuthFailure.unavailable();
        }
        try {
            ZoneId.of(identity.timeZone());
        } catch (DateTimeException ex) {
            throw AuthFailure.unavailable();
        }
        return role;
    }

    private boolean invalid(String value, int maxLength) {
        return value == null || value.isBlank() || value.length() > maxLength || value.indexOf(0) >= 0;
    }
}
