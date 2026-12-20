package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.LoginRequest;
import com.elevora.mobile.dto.request.ChangePasswordRequest;
import com.elevora.mobile.dto.response.SessionInfoResponse;
import com.elevora.mobile.dto.response.ProfileResponse;
import com.elevora.mobile.dto.response.PersonnelProfileResponse;
import com.elevora.mobile.dto.response.TokenResponse;
import com.elevora.mobile.security.AccessIdentity;

public interface AuthService {
    TokenResponse login(LoginRequest request);
    TokenResponse refresh(String token);
    ProfileResponse verifyAccess(AccessIdentity identity);
    PersonnelProfileResponse currentProfile(AccessIdentity identity);
    SessionInfoResponse currentSession(AccessIdentity identity);
    void changePassword(AccessIdentity identity, ChangePasswordRequest request);
    void logout(AccessIdentity identity);
}
