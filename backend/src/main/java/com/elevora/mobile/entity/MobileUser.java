package com.elevora.mobile.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@org.hibernate.annotations.DynamicUpdate
@Table(name = "kullanicilar", schema = "public")
public class MobileUser {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "organizasyon_id")
    private long organizationId;

    @Column(name = "crm_kullanici_id")
    private Long crmId;

    @Column(name = "parola_hash")
    private String passwordHash;

    @Column(name = "ad")
    private String firstName;

    @Column(name = "soyad")
    private String lastName;

    @Column(name = "eposta")
    private String email;

    @Column(name = "telefon")
    private String phone;

    @Column(name = "profil_fotografi_referansi")
    private String photoReference;

    @Column(name = "aktif_mi")
    private boolean active;

    @Column(name = "mobil_erisim_aktif_mi")
    private boolean mobileEnabled;

    @Column(name = "crm_oturum_surumu")
    private Long crmVersion;

    @Column(name = "son_giris_tarihi")
    private Instant lastLoginAt;

    @Column(name = "son_senkronizasyon_tarihi")
    private Instant syncedAt;

    @Column(name = "olusturulma_tarihi", insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "guncellenme_tarihi")
    private Instant updatedAt;

    protected MobileUser() {}

    public Long id() { return id; }
    public long organizationId() { return organizationId; }
    public Long crmId() { return crmId; }
    public String firstName() { return firstName; }
    public String lastName() { return lastName; }
    public String email() { return email; }
    public String phone() { return phone; }
    public String passwordHash() { return passwordHash; }
    public boolean active() { return active; }
    public boolean mobileEnabled() { return mobileEnabled; }
    public Long crmVersion() { return crmVersion; }

    public void changePasswordHash(String hash, Instant now) {
        passwordHash = hash;
        updatedAt = now;
    }

    public void recordLocalLogin(Instant now) {
        lastLoginAt = now;
        updatedAt = now;
    }

    public MobileUser(long organizationId, long crmId) {
        this.organizationId = organizationId;
        this.crmId = crmId;
    }

    public void recordLogin(String firstName, String lastName, String email, long version, Instant now) {
        synchronizeProfile(firstName, lastName, email, version, now);
        lastLoginAt = now;
    }

    public void synchronizeProfile(String firstName, String lastName, String email, long version, Instant now) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        crmVersion = version;
        active = true;
        mobileEnabled = true;
        syncedAt = now;
        updatedAt = now;
    }
}
