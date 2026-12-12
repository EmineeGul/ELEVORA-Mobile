package com.elevora.mobile.config;

import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("mobile.auth")
public record AuthProperties(String jwtKey, Duration accessTtl, Duration refreshTtl,
                             String crmBaseUrl, String crmServiceToken) {
    public AuthProperties {
        if (accessTtl == null || accessTtl.toSeconds() < 1 || refreshTtl == null
                || refreshTtl.compareTo(accessTtl) < 0) {
            throw new IllegalArgumentException("Invalid mobile token lifetimes");
        }
    }

    @Override
    public String toString() { return "AuthProperties"; }
}
