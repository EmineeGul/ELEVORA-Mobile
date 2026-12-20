package com.elevora.mobile.dto.response;

import java.time.Instant;

public record SessionInfoResponse(Instant startedAt, Instant lastSeenAt, Instant expiresAt,
                                  String deviceName, String platform, String osVersion, String appVersion) {}
