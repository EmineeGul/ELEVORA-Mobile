package com.elevora.mobile.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "roller", schema = "public")
public class Role {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "rol_kodu")
    private String code;

    @Column(name = "rol_adi")
    private String name;

    @Column(name = "aciklama")
    private String description;

    protected Role() {}

    public Long id() { return id; }
    public String code() { return code; }


}
