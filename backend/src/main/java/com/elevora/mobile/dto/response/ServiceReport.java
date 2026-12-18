package com.elevora.mobile.dto.response;

import java.time.Instant;
import java.util.List;
import java.util.Map;

public record ServiceReport(TaskDetail detail, boolean editable, boolean historical,
        Map<String,Object> content, Draft draft, String sourceHash, Readiness readiness,
        Instant submittedAt, Long breakMilliseconds, List<Event> events) {
    public record Draft(String number, long version, long lockVersion, String description,
            String recommendations, List<String> suggestions, Long author, Long declaredBy,
            Instant declaredAt, String contentHash, Instant savedAt) {}
    public record Readiness(int percent, Map<String,Boolean> sections, List<String> errors) {}
    public record Event(String name, Instant time) {}
}
