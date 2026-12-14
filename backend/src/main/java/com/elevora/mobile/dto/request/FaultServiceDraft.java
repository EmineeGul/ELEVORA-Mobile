package com.elevora.mobile.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import com.elevora.mobile.dto.request.MaintenanceDraft.Severity;
import com.elevora.mobile.dto.request.MaintenanceDraft.Intervention;

public record FaultServiceDraft(@NotNull @PositiveOrZero Long version,
        @NotNull @Valid List<@NotNull @Valid Check> checks,
        @NotNull Set<@NotNull Operation> operations,
        InitialState initialState, Entrapment entrapment, @Size(max = 1000) String inspection,
        Boolean faultFound, @Size(max = 1000) String serviceEvaluation,
        Category category, @Size(max = 200) String component, @Size(max = 80) String faultCode,
        Diagnosis diagnosis, Severity severity, @Size(max = 1000) String diagnosisNotes,
        @Size(max = 1000) String interventionNotes, @Size(max = 1000) String notes,
        Outcome outcome, @Size(max = 1000) String resolution, Recommendation recommendation,
        Boolean followUp, FollowUpReason followUpReason, @Size(max = 1000) String followUpNotes,
        Priority followUpPriority, LocalDate followUpDate) {

    public enum InitialState { WORKING, IRREGULAR, STOPPED, OUT_OF_SERVICE }
    public enum Entrapment { PRESENT, NONE, UNVERIFIED }
    public enum Category { DOOR, ELECTRICAL, MECHANICAL, PANEL, MOTOR_DRIVE, SENSOR, SAFETY, COMMUNICATION, OTHER, UNKNOWN }
    public enum Diagnosis { CONFIRMED, PRELIMINARY, FURTHER_INSPECTION, UNKNOWN }
    public enum Operation { INSPECTION, ELECTRICAL, MECHANICAL, DOORS, SENSORS, REPLACEMENT, ADJUSTMENTS, CLEANING, TESTS, OTHER }
    public enum Result { PASSED, FAILED, NOT_APPLICABLE, NOT_PERFORMED }
    public enum Outcome { FIXED, TEMPORARY, UNRESOLVED, FURTHER_INSPECTION, SERVICE_COMPLETED }
    public enum Recommendation { REOPEN, KEEP_OUT, AUTHORIZED_REVIEW }
    public enum FollowUpReason { PART, SPECIALIST, INSPECTION, MANUFACTURER, SAFETY_REVIEW, OTHER }
    public enum Priority { dusuk, orta, yuksek, kritik }

    public record Check(@Positive long itemId, @NotNull Result result, @Size(max = 1000) String explanation,
                        Severity severity, Intervention intervention, Boolean blocksSafeUse,
                        @Size(max = 1000) String remediation, Boolean retested) {}


}
