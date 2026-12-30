package com.elevora.mobile.security;

import com.elevora.mobile.config.AuthProperties;
import com.elevora.mobile.enums.MobileRole;
import com.elevora.mobile.exception.AuthFailure;
import java.nio.charset.StandardCharsets;
import java.security.*;
import java.time.Instant;
import java.util.*;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

@Component
@Profile("!bootstrap")
public class TokenService {
    private static final String ISSUER = "elevora-mobile";
    private static final String AUDIENCE = "elevora-mobile-api";
    private static final Base64.Encoder URL_ENCODER = Base64.getUrlEncoder().withoutPadding();
    private static final Base64.Decoder URL_DECODER = Base64.getUrlDecoder();
    private static final String HEADER = URL_ENCODER.encodeToString(
            "{\"alg\":\"HS256\",\"typ\":\"JWT\"}".getBytes(StandardCharsets.US_ASCII));

    private final ObjectMapper json;
    private final AuthProperties properties;
    private final SecretKeySpec key;
    private final SecureRandom random = new SecureRandom();

    public TokenService(ObjectMapper json, AuthProperties properties) {
        this.json = json;
        this.properties = properties;
        byte[] bytes;
        try {
            bytes = Base64.getDecoder().decode(Objects.toString(properties.jwtKey(), ""));
        } catch (IllegalArgumentException ex) {
            throw new IllegalStateException("JWT signing key must be Base64");
        }
        if (bytes.length < 32) {
            throw new IllegalStateException("JWT signing key requires at least 32 random bytes");
        }
        key = new SecretKeySpec(bytes, "HmacSHA256");
        Arrays.fill(bytes, (byte) 0);
    }

    public String issue(AccessIdentity identity, Instant now) {
        return issue(identity, now, AUDIENCE, now.plus(properties.accessTtl()));
    }

    public String issueLogout(AccessIdentity identity, Instant now) {
        return issue(identity, now, AUDIENCE + "-logout", now.plus(properties.refreshTtl()));
    }

    private String issue(AccessIdentity identity, Instant now, String audience, Instant expiry) {
        String payload = URL_ENCODER.encodeToString(json.writeValueAsBytes(Map.of(
                "iss", ISSUER, "aud", audience, "sub", Long.toString(identity.userId()),
                "org", identity.organizationId(), "role", identity.role().name(), "sid", identity.sessionId(),
                "iat", now.getEpochSecond(), "exp", expiry.getEpochSecond())));
        String input = HEADER + "." + payload;
        return input + "." + URL_ENCODER.encodeToString(sign(input));
    }

    public AccessIdentity verify(String token, Instant now) {
        return verify(token, now, false);
    }

    AccessIdentity verify(String token, Instant now, boolean logout) {
        if (token.length() > 2048) {
            throw AuthFailure.unauthorized();
        }
        String[] parts = token.split("\\.", -1);
        if (parts.length != 3 || !HEADER.equals(parts[0])) {
            throw AuthFailure.unauthorized();
        }
        try {
            byte[] signature = URL_DECODER.decode(parts[2]);
            if (!MessageDigest.isEqual(signature, sign(parts[0] + "." + parts[1]))
                    || !URL_ENCODER.encodeToString(signature).equals(parts[2])) {
                throw AuthFailure.unauthorized();
            }
            var claims = json.readTree(URL_DECODER.decode(parts[1]));
            var expires = claims.path("exp");
            var organization = claims.path("org");
            String audience = claims.path("aud").asString();
            boolean validAudience = AUDIENCE.equals(audience) || (logout && (AUDIENCE + "-logout").equals(audience));
            if (!ISSUER.equals(claims.path("iss").asString()) || !validAudience
                    || !expires.isIntegralNumber() || !expires.canConvertToLong()
                    || expires.asLong() <= now.getEpochSecond() || !organization.isIntegralNumber()
                    || !organization.canConvertToLong() || organization.asLong() <= 0) {
                throw AuthFailure.unauthorized();
            }
            long subject = Long.parseLong(claims.path("sub").asString());
            if (subject <= 0) {
                throw AuthFailure.unauthorized();
            }
            return new AccessIdentity(subject, organization.asLong(),
                    MobileRole.valueOf(claims.path("role").asString()), UUID.fromString(claims.path("sid").asString()));
        } catch (IllegalArgumentException | tools.jackson.core.JacksonException ex) {
            throw AuthFailure.unauthorized();
        }
    }

    public String newRefreshToken() {
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        return URL_ENCODER.encodeToString(bytes);
    }

    public String hashRefresh(String token) {
        if (token == null || !token.matches("[A-Za-z0-9_-]{43}")) {
            throw AuthFailure.unauthorized();
        }
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(StandardCharsets.US_ASCII)));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException(ex);
        }
    }

    private byte[] sign(String input) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(key);
            return mac.doFinal(input.getBytes(StandardCharsets.US_ASCII));
        } catch (GeneralSecurityException ex) {
            throw new IllegalStateException(ex);
        }
    }
}
