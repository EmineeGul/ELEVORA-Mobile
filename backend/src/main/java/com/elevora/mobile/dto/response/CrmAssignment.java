package com.elevora.mobile.dto.response;

import java.time.LocalDateTime;

public record CrmAssignment(long crmOrganizationId, long crmTaskId, long crmUserId, long version,
                         boolean mobile, Long customerId, Long elevatorId, String number, String title,
                         String type, String priority, String description, LocalDateTime scheduled, LocalDateTime deadline,
                         Long assignmentId, java.util.List<Check> checks, boolean cancelled, Long maintenanceId, boolean fieldEligible) {
    public record Check(long id, String title, boolean required, int position) {}

    public CrmAssignment(long organization, long task, long person, long version, boolean mobile,
                         Long customer, Long elevator, String number, String title, String type,
                         String priority, String description, LocalDateTime scheduled, LocalDateTime deadline,
                         Long assignment, java.util.List<Check> checks, boolean cancelled) {
        this(organization, task, person, version, mobile, customer, elevator, number, title, type,
                priority, description, scheduled, deadline, assignment, checks, cancelled, null, false);
    }

    public CrmAssignment(long organization, long task, long person, long version, boolean mobile,
                         Long customer, Long elevator, String number, String title, String type,
                         String priority, String description, LocalDateTime scheduled, LocalDateTime deadline,
                         Long assignment, java.util.List<Check> checks) {
        this(organization, task, person, version, mobile, customer, elevator, number, title, type,
                priority, description, scheduled, deadline, assignment, checks, false);
    }

    public CrmAssignment(long crmOrganizationId, long crmTaskId, long crmUserId, long version,
                         boolean mobile, Long customerId, Long elevatorId, String number, String title,
                         String type, String priority, String description, LocalDateTime scheduled,
                         LocalDateTime deadline, Long assignmentId) {
        this(crmOrganizationId, crmTaskId, crmUserId, version, mobile, customerId, elevatorId, number,
                title, type, priority, description, scheduled, deadline, assignmentId, java.util.List.of());
    }
    @Override public String toString() { return "CrmAssignment"; }
}
