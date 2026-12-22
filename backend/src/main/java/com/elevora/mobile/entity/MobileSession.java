package com.elevora.mobile.entity;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@org.hibernate.annotations.DynamicUpdate
@Table(name = "mobil_oturumlar", schema = "public")
public class MobileSession {
    @Id
    @Column(name = "id")
    private UUID id;

    @Column(name = "organizasyon_id")
    private long organizationId;

    @Column(name = "kullanici_id")
    private long userId;

    @Column(name = "cihaz_id")
    private long deviceId;

    @Column(name = "refresh_token_hash")
    private String refreshHash;

    @Column(name = "crm_oturum_surumu", updatable = false)
    private Long crmSessionVersion;

    @Column(name = "crm_parola_oturum_surumu", updatable = false)
    private Long crmPasswordVersion;

    @Column(name = "olusturulma_tarihi")
    private Instant createdAt;

    @Column(name = "son_etkinlik_tarihi")
    private Instant lastSeenAt;

    @Column(name = "sona_erme_tarihi")
    private Instant expiresAt;

    @Column(name = "iptal_tarihi")
    private Instant revokedAt;

    @Column(name = "iptal_nedeni")
    private String revokeReason;

    protected MobileSession() {}

    public UUID id() { return id; }
    public long organizationId() { return organizationId; }
    public long userId() { return userId; }
    public long deviceId() { return deviceId; }
    public Instant createdAt() { return createdAt; }
    public Instant lastSeenAt() { return lastSeenAt; }
    public Instant expiresAt() { return expiresAt; }
    public String refreshHash() { return refreshHash; }

    public MobileSession(long organizationId, long userId, long deviceId, Instant now) {
        this(organizationId, userId, deviceId, now, null, null);
    }

    public MobileSession(long organizationId, long userId, long deviceId, Instant now,
                         Long crmSessionVersion, Long crmPasswordVersion) {
        this.crmSessionVersion = crmSessionVersion;
        this.crmPasswordVersion = crmPasswordVersion;
        id = UUID.randomUUID();
        this.organizationId = organizationId;
        this.userId = userId;
        this.deviceId = deviceId;
        createdAt = now;
    }

    public boolean hasCrmVersions() {
        return crmSessionVersion != null && crmPasswordVersion != null;
    }

    public boolean matchesVersions(Long organizationVersion, Long passwordVersion) {
        return java.util.Objects.equals(crmSessionVersion, organizationVersion)
                && java.util.Objects.equals(crmPasswordVersion, passwordVersion);
    }

    public boolean isActive(Instant now) {
        return revokedAt == null && expiresAt.isAfter(now);
    }

    public void rotate(String hash, Instant now, Instant expiry) {
        refreshHash = hash;
        lastSeenAt = now;
        expiresAt = expiry;
    }

    public void revoke(Instant now) {
        revokedAt = now;
        revokeReason = "LOGOUT";
    }
}
