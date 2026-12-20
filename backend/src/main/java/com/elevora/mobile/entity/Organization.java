package com.elevora.mobile.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "organizasyonlar", schema = "public")
public class Organization {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "crm_organizasyon_id")
    private Long crmId;

    @Column(name = "firma_adi")
    private String name;

    @Column(name = "aktif_mi")
    private boolean active;

    @Column(name = "zaman_dilimi")
    private String timeZone;

    @Column(name = "son_senkronizasyon_tarihi")
    private Instant syncedAt;

    @Column(name = "olusturulma_tarihi", insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "guncellenme_tarihi")
    private Instant updatedAt;

    protected Organization() {}

    public Long id() { return id; }
    public Long crmId() { return crmId; }
    public String name() { return name; }
    public String timeZone() { return timeZone; }
    public boolean active() { return active; }


}
