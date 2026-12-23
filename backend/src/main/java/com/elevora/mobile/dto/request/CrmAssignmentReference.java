package com.elevora.mobile.dto.request;

public record CrmAssignmentReference(long crmOrganizationId, long crmTaskId, long crmUserId,
                                     Long cancellationVersion, Long editVersion, Boolean linksChanged) {
    public CrmAssignmentReference(long organization, long task, long person, Long cancellationVersion) {
        this(organization, task, person, cancellationVersion, null, null);
    }
    public CrmAssignmentReference(long organization, long task, long person) {
        this(organization, task, person, null);
    }
}
