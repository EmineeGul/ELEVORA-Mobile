package com.elevora.mobile.dto.response;

import com.elevora.mobile.enums.MobileRole;

public record ProfileResponse(long userId, Long crmUserId, String firstName, String lastName, String email,
                              long organizationId, String organizationName, MobileRole role) {
    @Override
    public String toString() { return "ProfileResponse"; }
}
