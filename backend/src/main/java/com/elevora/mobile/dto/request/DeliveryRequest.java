package com.elevora.mobile.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

public record DeliveryRequest(@NotNull @Valid Submission report, @NotNull @Valid Fields fields,
        boolean accepted, @Size(max=700000) String png, String declarationVersion) {
    public record Fields(@Size(max=200) String name, @Size(max=50) String authority,
            @Size(max=250) String other, @Size(max=32) String phone, boolean unsigned,
            @Size(max=80) String reason, @Size(max=1000) String explanation,
            @Size(max=2000) String comment, java.util.UUID evidenceId) {}
}
