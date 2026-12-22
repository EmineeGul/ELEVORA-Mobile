package com.elevora.mobile.dto.response;

import java.time.LocalDateTime;

public record CrmAssignment(long crmOrganizationId, long crmTaskId, long crmUserId, long version,
                         boolean mobile, Long customerId, Long elevatorId, String number, String title,
                         String type, String priority, String description, LocalDateTime scheduled, LocalDateTime deadline,
                         Long assignmentId) {
    @Override public String toString() { return "CrmAssignment"; }
}
