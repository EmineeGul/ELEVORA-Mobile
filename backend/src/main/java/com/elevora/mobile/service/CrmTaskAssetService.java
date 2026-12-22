package com.elevora.mobile.service;

public interface CrmTaskAssetService {
    Assets assignedTaskAssets(long crmTaskId);

    record Assets(long crmOrganizationId, long crmUserId, long crmTaskId,
                         long crmCustomerId, String customerName, String customerAddress,
                         Long crmElevatorId, String elevatorCode, String brand, String model,
                         String elevatorLocationAddress) {
        @Override public String toString() { return "Assets"; }
    }
}
