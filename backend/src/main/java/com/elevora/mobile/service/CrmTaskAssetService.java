package com.elevora.mobile.service;

public interface CrmTaskAssetService {
    Assets assignedTaskAssets(long crmTaskId);

    record Label(long organization, long person, long task, long customer, Long elevator,
                 String customerName, String elevatorCode) {}
    record Names(String customerName, String elevatorCode) {}
    record Labels(java.util.Map<Long, Label> rows) {
        public Names forTask(Long task, Long customer, Long elevator) {
            var row = task == null ? null : rows.get(task);
            if (row == null || !java.util.Objects.equals(customer, row.customer())) return null;
            return new Names(row.customerName(), elevator != null && elevator.equals(row.elevator())
                    ? row.elevatorCode() : null);
        }
    }

    default Labels labels(java.util.List<Long> tasks) { return new Labels(java.util.Map.of()); }

    record Assets(long crmOrganizationId, long crmUserId, long crmTaskId,
                         long crmCustomerId, String customerName, String customerAddress,
                         Long crmElevatorId, String elevatorCode, String brand, String model,
                         String elevatorLocationAddress, String customerPhone) {
        @Override public String toString() { return "Assets"; }
    }
}
