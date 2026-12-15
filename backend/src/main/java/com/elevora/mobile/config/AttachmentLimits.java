package com.elevora.mobile.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

@ConfigurationProperties("mobile.files")
public record AttachmentLimits(@DefaultValue("10485760") long bytes,
        @DefaultValue("50") int photos, @DefaultValue("20") int documents,
        @DefaultValue("262144000") long taskBytes, @DefaultValue("10737418240") long organizationBytes,
        @DefaultValue("30") int retentionDays) {
    public AttachmentLimits {
        if (bytes <= 0 || bytes > 10485760 || photos <= 0 || documents <= 0 || taskBytes <= 0
                || organizationBytes <= 0 || retentionDays < 30) throw new IllegalArgumentException("mobile.files");
    }
}
