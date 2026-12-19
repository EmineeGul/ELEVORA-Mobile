package com.elevora.mobile.dto.response;

import java.time.LocalDateTime;

public record CustomerSummary(
        long customerId, String name, String code, String type,
        Long buildingCount, Long elevatorCount, long activeTaskCount, long openFaultCount,
        String contactPerson, String phone, String email, String address,
        LocalDateTime nextMaintenanceAt, LocalDateTime lastCompletedAt, Long totalElevatorCount) {}
