package com.elevora.mobile.dto.request;

import jakarta.validation.constraints.NotBlank;

public record Revision(@NotBlank String explanation) {}
