package com.elevora.mobile.mapper;

import com.elevora.mobile.dto.response.ProfileResponse;
import com.elevora.mobile.security.AccessIdentity;
import com.elevora.mobile.service.CrmAuthenticationClient.Identity;
import org.springframework.stereotype.Component;

@Component
public class ProfileMapper {
    public ProfileResponse toResponse(AccessIdentity local, Identity crm) {
        return new ProfileResponse(local.userId(), crm.crmUserId(), crm.firstName(), crm.lastName(), crm.email(),
                local.organizationId(), crm.organizationName(), local.role());
    }
}
