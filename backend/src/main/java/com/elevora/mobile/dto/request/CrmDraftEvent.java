package com.elevora.mobile.dto.request;

import com.elevora.mobile.dto.response.MaintenanceOperation.Category;
import java.time.Instant;
import java.util.List;

public record CrmDraftEvent(long crmOrganizationId, long crmTaskId, long crmUserId, long assignmentId,
                            long sessionVersion, String type, long formId, long version, Instant savedAt,
                            long answered, long total, List<Category> categories,
                            MaintenanceDraft maintenance, FaultServiceDraft faultService) {
    @Override public String toString() { return "CrmDraftEvent"; }
}
