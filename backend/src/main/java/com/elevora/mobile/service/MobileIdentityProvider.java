package com.elevora.mobile.service;

import com.elevora.mobile.entity.MobileUser;
import com.elevora.mobile.entity.Organization;
import com.elevora.mobile.enums.MobileRole;

public interface MobileIdentityProvider {
    Identity authenticate(String email, String password);

    default Identity changeInitialPassword(String email, String password, String newPassword, String confirmation) {
        throw com.elevora.mobile.exception.AuthFailure.forbidden();
    }

    Identity currentAccess(long organizationId, long userId);

    record Identity(MobileUser user, Organization organization, MobileRole role,
                    Long crmSessionVersion, Long crmPasswordVersion) {
        public Identity(MobileUser user, Organization organization, MobileRole role) {
            this(user, organization, role, null, null);
        }
    }
}
