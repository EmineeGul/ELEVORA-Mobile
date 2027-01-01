package com.elevora.mobile.service;

import com.elevora.mobile.dto.response.CustomerDetail;
import java.util.List;

public interface ElevatorQrService {
    record Maintenance(String number, java.time.LocalDateTime completedAt) {}

    record Target(long customerId, long elevatorId,
                         String elevatorCode, String brand, String model, String serial, String capacity,
                         String customerName, String address, String customerAddress,
                         List<CustomerDetail.ActiveTask> activeTasks,
                         List<Maintenance> maintenanceHistory) {
        @Override public String toString() { return "Target"; }
    }
    Target resolve(String code);
}
