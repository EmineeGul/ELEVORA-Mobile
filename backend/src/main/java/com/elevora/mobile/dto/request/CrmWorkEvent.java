package com.elevora.mobile.dto.request;

import java.time.OffsetDateTime;

public record CrmWorkEvent(long crmOrganizationId, long crmTaskId, long crmUserId, long assignmentId,
                             long sessionVersion, long eventId, String operation, OffsetDateTime occurredAt,
                             String status, OffsetDateTime startedAt, long elapsedMs) {}
