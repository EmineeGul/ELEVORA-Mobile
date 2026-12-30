package com.elevora.mobile.dto.response;

public record TokenResponse(String accessToken, String refreshToken, String tokenType,
                            long expiresIn, ProfileResponse user, String logoutToken) {
    @Override
    public String toString() { return "TokenResponse"; }
}
