package com.elevora.mobile.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "kullanici_rolleri", schema = "public")
@IdClass(UserRole.Key.class)
public class UserRole {
    @Id
    @Column(name = "organizasyon_id")
    private Long organizationId;

    @Id
    @Column(name = "kullanici_id")
    private Long userId;

    @Id
    @Column(name = "rol_id")
    private Long roleId;

    @Column(name = "atanma_tarihi", insertable = false, updatable = false)
    private Instant assignedAt;

    protected UserRole() {}

    public Long organizationId() { return organizationId; }
    public Long userId() { return userId; }
    public Long roleId() { return roleId; }

    public record Key(Long organizationId, Long userId, Long roleId) implements java.io.Serializable {}
}
