package com.elevora.mobile.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "mobil_cihazlar", schema = "public")
public class MobileDevice {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "organizasyon_id")
    private long organizationId;

    @Column(name = "kullanici_id")
    private long userId;

    @Column(name = "cihaz_kimligi")
    private String identifier;

    @Column(name = "cihaz_adi")
    private String name;

    @Column(name = "platform")
    private String platform;

    @Column(name = "isletim_sistemi_surumu")
    private String osVersion;

    @Column(name = "uygulama_surumu")
    private String appVersion;

    @Column(name = "bildirim_tokeni")
    private byte[] notificationToken;

    @Column(name = "aktif_mi")
    private boolean active;

    @Column(name = "son_etkinlik_tarihi")
    private Instant lastSeenAt;

    @Column(name = "olusturulma_tarihi", insertable = false, updatable = false)
    private Instant createdAt;

    protected MobileDevice() {}

    public Long id() { return id; }
    public long organizationId() { return organizationId; }
    public long userId() { return userId; }
    public boolean active() { return active; }
    public String name() { return name; }
    public String platform() { return platform; }
    public String osVersion() { return osVersion; }
    public String appVersion() { return appVersion; }

    public MobileDevice(long organizationId, long userId, String identifier) {
        this.organizationId = organizationId;
        this.userId = userId;
        this.identifier = identifier;
    }

    public void recordLogin(String name, String platform, Instant now) {
        this.name = name;
        this.platform = platform;
        active = true;
        lastSeenAt = now;
    }
}
