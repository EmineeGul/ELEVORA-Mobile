package com.elevora.mobile.dto.response;

import com.elevora.mobile.dto.request.DeliveryRequest.Fields;
import java.time.Instant;
import java.util.Map;

public record Delivery(long version, Long id, String status, Fields fields, Instant attemptedAt,
        Instant deliveredAt, Instant signedAt, String declaration, String declarationVersion,
        boolean changed, boolean ready, Map<String,Boolean> checks, String reportHash, Long reportVersion,
        boolean signatureRequired) {}
