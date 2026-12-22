package com.elevora.mobile.dto.request;

import jakarta.validation.constraints.*;

public record LoginRequest(
        @NotBlank @Email @Size(max = 254) String email,
        @NotBlank @Size(max = 1024) String password,
        @NotBlank @Size(max = 128) @Pattern(regexp = "[^\\p{Cntrl}]*") String deviceId,
        @Size(max = 120) @Pattern(regexp = "[^\\p{Cntrl}]*") String deviceName,
        @NotNull @Pattern(regexp = "ANDROID|IOS") String platform,
        @Size(max = 72) String newPassword,
        @Size(max = 72) String confirmation) {

    public LoginRequest(String email, String password, String deviceId, String deviceName, String platform) {
        this(email, password, deviceId, deviceName, platform, null, null);
    }

    @Override
    public String toString() { return "LoginRequest"; }
}
