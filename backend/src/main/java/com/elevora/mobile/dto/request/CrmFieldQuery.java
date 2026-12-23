package com.elevora.mobile.dto.request;

import java.util.Map;
import java.util.UUID;

public record CrmFieldQuery(long crmOrganizationId, long crmTaskId, long crmUserId, long assignmentId,
                            Map<UUID, String> known, Long materialVersion, String expectedStatus) {}
