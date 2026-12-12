package com.elevora.mobile.dto.request;

import jakarta.validation.constraints.*;

public record LoginRequest(
        @NotBlank @Email @Size(max = 254) String email,
        @NotBlank @Size(max = 1024) String password,
        @NotBlank @Size(max = 128) @Pattern(regexp = "[^\\p{Cntrl}]*") String deviceId,
        @Size(max = 120) @Pattern(regexp = "[^\\p{Cntrl}]*") String deviceName,
        @NotNull @Pattern(regexp = "ANDROID|IOS") String platform) {

    @Override
    public String toString() { return "LoginRequest"; }
}
