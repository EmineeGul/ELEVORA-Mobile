package com.elevora.mobile.mapper;

import com.elevora.mobile.dto.response.ProfileResponse;
import com.elevora.mobile.service.MobileIdentityProvider.Identity;
import org.springframework.stereotype.Component;

@Component
public class ProfileMapper {
    public ProfileResponse toResponse(Identity identity) {
        var user = identity.user();
        return new ProfileResponse(user.id(), user.crmId(), user.firstName(), user.lastName(), user.email(),
                identity.organization().id(), identity.organization().name(), identity.role());
    }
}
