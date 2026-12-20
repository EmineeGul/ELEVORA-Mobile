package com.elevora.mobile.mapper;

import com.elevora.mobile.dto.response.ProfileResponse;
import com.elevora.mobile.dto.response.PersonnelProfileResponse;
import com.elevora.mobile.repository.DashboardRepository.MonthlyCompletions;
import com.elevora.mobile.service.MobileIdentityProvider.Identity;
import org.springframework.stereotype.Component;

@Component
public class ProfileMapper {
    public PersonnelProfileResponse toPersonnelResponse(Identity identity, MonthlyCompletions counts) {
        var user = identity.user();
        var organization = identity.organization();
        return new PersonnelProfileResponse(
                user.id(), user.crmId(), user.firstName(), user.lastName(), user.email(), user.phone(),
                organization.id(), organization.name(), null, null, null, identity.role(), null, user.active(),
                counts == null ? null : counts.getTotal(),
                counts == null ? null : counts.getMaintenance(),
                counts == null ? null : counts.getFaultService());
    }

    public ProfileResponse toResponse(Identity identity) {
        var user = identity.user();
        return new ProfileResponse(user.id(), user.crmId(), user.firstName(), user.lastName(), user.email(),
                identity.organization().id(), identity.organization().name(), identity.role());
    }
}
