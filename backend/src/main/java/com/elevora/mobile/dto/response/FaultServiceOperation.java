package com.elevora.mobile.dto.response;

import com.elevora.mobile.dto.request.FaultServiceDraft;
import com.elevora.mobile.dto.request.FaultServiceDraft.Recommendation;
import java.time.Instant;
import java.util.List;
import java.util.Map;

public record FaultServiceOperation(TaskDetail task, Instant startedAt, boolean editable,
        Report report, FaultServiceDraft draft, Instant savedAt,
        List<MaintenanceOperation.Category> categories, List<MaintenanceOperation.Photo> photos,
        List<MaintenanceOperation.Material> materials, Readiness readiness) {

    public record Report(Long reference, Instant reportedAt, String description) {}
    public record Readiness(Map<String, Boolean> stages, List<String> errors,
                            List<Recommendation> allowedRecommendations, int percent, long passedChecks,
                            long recordedChecks) {}
}
