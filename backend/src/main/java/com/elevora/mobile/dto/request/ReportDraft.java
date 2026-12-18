package com.elevora.mobile.dto.request;

import jakarta.validation.constraints.*;
import java.util.SortedSet;

public record ReportDraft(@NotNull @PositiveOrZero Long lockVersion,
        @NotBlank String sourceHash, @NotNull @Size(max=2000) String description,
        @NotNull @Size(max=2000) String recommendations,
        @NotNull SortedSet<@NotNull Suggestion> suggestions, boolean declared) {
    public enum Suggestion { NONE, SERVICE, SAFETY, MONITOR, PART }
}
