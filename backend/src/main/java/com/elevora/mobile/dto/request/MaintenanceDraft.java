package com.elevora.mobile.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

public record MaintenanceDraft(
        @NotNull @PositiveOrZero Long version,
        @NotNull @Size(max = 2000) List<@NotNull @Valid Answer> answers,
        @NotNull Set<@NotNull Operation> operations,
        @Size(max = 1000) String otherOperations,
        @Size(max = 1000) String notes,
        Assessment assessment,
        Boolean followUp,
        @Size(max = 1000) String followUpNotes,
        Priority followUpPriority,
        LocalDate followUpDate) {

    public enum Result { SUITABLE, NONCONFORMING, NOT_APPLICABLE }
    public enum Severity { LOW, MEDIUM, HIGH, CRITICAL }
    public enum Intervention { RESOLVED, TEMPORARY, REQUIRED }
    public enum Assessment { SUITABLE, FOLLOW_UP, UNSAFE }
    public enum Priority { LOW, MEDIUM, HIGH, CRITICAL }
    public enum Operation { MECHANICAL, ELECTRICAL, DOORS, CLEANING, LUBRICATION, ADJUSTMENTS, SAFETY, FUNCTIONAL_TESTS }

    public record Answer(@Positive long itemId, @NotNull Result result, @Size(max = 1000) String explanation,
                         Severity severity, Intervention intervention, Boolean blocksSafeUse,
                         @Size(max = 1000) String resolution, Boolean retested) {}
}
