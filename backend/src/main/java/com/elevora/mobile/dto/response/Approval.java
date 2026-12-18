package com.elevora.mobile.dto.response;

import java.time.Instant;
import tools.jackson.databind.JsonNode;

public record Approval(long id, long taskId, long sender, Instant submittedAt, JsonNode content) {}
