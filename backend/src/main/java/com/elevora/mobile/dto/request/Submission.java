package com.elevora.mobile.dto.request;

import jakarta.validation.constraints.*;

public record Submission(@NotNull @PositiveOrZero Long version, Long reportVersion, Long lockVersion,
        String contentHash, @PositiveOrZero Long deliveryVersion) {}
