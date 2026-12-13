package com.elevora.mobile.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "gorevler")
public class DashboardTask {
    @Id
    private Long id;

    protected DashboardTask() {}
}
