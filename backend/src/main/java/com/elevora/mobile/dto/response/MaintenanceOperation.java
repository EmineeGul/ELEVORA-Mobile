package com.elevora.mobile.dto.response;

import com.elevora.mobile.dto.request.MaintenanceDraft;
import com.elevora.mobile.dto.request.MaintenanceDraft.Assessment;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

public record MaintenanceOperation(TaskDetail task, Instant startedAt, boolean editable,
                                   MaintenanceDraft draft, Instant savedAt, List<Category> categories,
                                   Progress progress, List<Issue> issues, List<Photo> photos, List<Material> materials,
                                   Readiness readiness) {
    public record Category(long id, String title, List<Item> items) {}
    public record Item(long id, String title, String description, boolean required, boolean allowsNotApplicable,
                       Boolean safetyControl) {
        public Item(long id, String title, String description, boolean required, boolean allowsNotApplicable) {
            this(id, title, description, required, allowsNotApplicable, null);
        }
    }
    public record Progress(long suitable, long nonconforming, long notApplicable, long pending, int percent) {}
    public record Issue(String title, MaintenanceDraft.Answer answer) {}
    public record Photo(long id, String category, String name) {}
    public record Material(String name, BigDecimal quantity, String unit) {}
    public record Readiness(List<String> errors, List<Assessment> allowedAssessments) {
        public boolean ready() { return errors.isEmpty(); }
    }
}
