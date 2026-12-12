package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.LoginRequest;
import com.elevora.mobile.dto.response.ProfileResponse;
import com.elevora.mobile.dto.response.TokenResponse;
import com.elevora.mobile.security.AccessIdentity;

public interface AuthService {
    TokenResponse login(LoginRequest request);
    TokenResponse refresh(String token);
    ProfileResponse verifyAccess(AccessIdentity identity);
    void logout(AccessIdentity identity);
}
