package com.elevora.mobile.dto.response;

import java.time.*;
import java.util.List;

public record Performance(String period, LocalDate date, String zone, Instant start, Instant endExclusive,
        Instant calculatedAt, String scope, boolean empty, long total, long completed, long closed,
        long cancelled, long missingDeadline, Workload current, Rate completion, Rate onTime, Rate managerApproval, Rate revision,
        Decisions decisions, DurationStats work, DurationStats maintenance, DurationStats intervention,
        List<Point> series) {
    public record Rate(long numerator, long denominator, Double percent) {}
    public record Workload(long pending, long overdue, long awaitingApproval, long awaitingCorrection) {}
    public record Decisions(long approved, long returned, long returnedTasks, long revisionStarts,
            Double averageWaitMs, long waitSamples, long crmApproved, long crmReturned,
            long localApproved, long localReturned) {}
    public record DurationStats(long samples, java.math.BigDecimal totalMs, Double averageMs) {}
    public record Point(OffsetDateTime start, Long completed) {}
}
