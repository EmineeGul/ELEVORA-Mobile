package com.elevora.mobile.unit;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.security.AccessIdentity;
import com.elevora.mobile.security.TokenService;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.UUID;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;
import static org.junit.jupiter.api.Assertions.*;

class TokenServiceTests {
    private static final Instant NOW = Instant.parse("2026-01-01T00:00:00Z");
    private static final Duration ACCESS_TTL = Duration.ofMinutes(15);
    private static final Duration REFRESH_TTL = Duration.ofDays(7);

    private final ObjectMapper json = new ObjectMapper();
    private final byte[] key = new SecureRandom().generateSeed(32);
    private final TokenService tokens = new TokenService(json,
            new AuthProperties(Base64.getEncoder().encodeToString(key), ACCESS_TTL, REFRESH_TTL, null, null));

    @Test
    void verifiesIssuedTokenUntilItsExclusiveExpiry() {
        var identity = new AccessIdentity(1, 2, MobileRole.FIELD_PERSONNEL, UUID.randomUUID());
        String jwt = tokens.issue(identity, NOW);
        assertEquals(identity, tokens.verify(jwt, NOW.plusSeconds(899)));
        assertThrows(AuthFailure.class, () -> tokens.verify(jwt, NOW.plusSeconds(900)));
    }

    @Test
    void rejectsIncorrectIssuerAndAudienceEvenWithValidSignature() throws Exception {
        var identity = new AccessIdentity(1, 2, MobileRole.COMPANY_ADMIN, UUID.randomUUID());
        String jwt = tokens.issue(identity, NOW);
        String invalidIssuer = changeClaim(jwt, "iss");
        String invalidAudience = changeClaim(jwt, "aud");
        assertThrows(AuthFailure.class, () -> tokens.verify(invalidIssuer, NOW));
        assertThrows(AuthFailure.class, () -> tokens.verify(invalidAudience, NOW));
    }

    @Test
    void requiresSigningKeyAndValidRefreshFormat() {
        assertThrows(IllegalStateException.class,
                () -> new TokenService(json, new AuthProperties("", ACCESS_TTL, REFRESH_TTL, null, null)));
        assertThrows(AuthFailure.class, () -> tokens.hashRefresh("invalid"));
        var signed = tokens.newRefreshToken();
        assertNotEquals(signed, tokens.newRefreshToken());
        assertTrue(tokens.hashRefresh(signed).matches("[0-9a-f]{64}"));
    }

    private String changeClaim(String jwt, String claim) throws Exception {
        String[] parts = jwt.split("\\.");
        var payload = (tools.jackson.databind.node.ObjectNode) json.readTree(Base64.getUrlDecoder().decode(parts[1]));
        payload.put(claim, "unexpected");
        var encoding = Base64.getUrlEncoder().withoutPadding();
        String message = parts[0] + "." + encoding.encodeToString(json.writeValueAsBytes(payload));
        var mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(key, "HmacSHA256"));
        return message + "." + encoding.encodeToString(mac.doFinal(message.getBytes(StandardCharsets.US_ASCII)));
    }
}
