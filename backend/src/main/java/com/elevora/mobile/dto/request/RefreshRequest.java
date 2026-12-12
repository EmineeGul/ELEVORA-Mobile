package com.elevora.mobile.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record RefreshRequest(@NotNull @Size(max = 128) String refreshToken) {
    @Override
    public String toString() { return "RefreshRequest"; }
}
