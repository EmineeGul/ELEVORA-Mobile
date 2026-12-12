package com.elevora.mobile.dto.response;

public record TokenResponse(String accessToken, String refreshToken, String tokenType,
                            long expiresIn, ProfileResponse user) {
    @Override
    public String toString() { return "TokenResponse"; }
}
