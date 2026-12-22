package com.elevora.mobile.service;

public interface CrmAuthenticationClient {
    Identity authenticate(String email, String password);
    Identity changeInitialPassword(String email, String password, String newPassword, String confirmation);
    Identity currentAccess(long crmOrganizationId, long crmUserId);

    record Identity(Long crmOrganizationId, Long crmUserId, String organizationName, String timeZone,
                    String firstName, String lastName, String email, Boolean organizationActive,
                    Boolean userActive, Boolean mobileAllowed, String role, Long sessionVersion) {}
}
