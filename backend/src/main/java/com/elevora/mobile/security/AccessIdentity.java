package com.elevora.mobile.security;

import com.elevora.mobile.enums.MobileRole;
import java.util.UUID;

public record AccessIdentity(long userId, long organizationId, MobileRole role, UUID sessionId) {}
