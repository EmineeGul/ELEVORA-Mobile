package com.elevora.mobile.dto.response;

import com.elevora.mobile.enums.MobileRole;
import com.fasterxml.jackson.annotation.JsonInclude;

@JsonInclude(JsonInclude.Include.ALWAYS)
public record PersonnelProfileResponse(
        long userId, Long crmUserId, String firstName, String lastName, String email, String phone,
        long organizationId, String organizationName, String personnelCode, String department,
        String position, MobileRole role, String serviceRegion, boolean accountActive,
        Long monthlyCompletedTasks, Long monthlyCompletedMaintenance, Long monthlyCompletedFaultService) {
    @Override
    public String toString() { return "PersonnelProfileResponse"; }
}
