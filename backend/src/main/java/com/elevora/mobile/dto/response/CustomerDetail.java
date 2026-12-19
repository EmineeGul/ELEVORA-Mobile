package com.elevora.mobile.dto.response;

import java.time.LocalDateTime;
import java.util.List;

public record CustomerDetail(CustomerSummary customer, List<Long> buildingIds, List<Elevator> elevators,
                             LocalDateTime lastMaintenanceAt, List<Long> taskIds) {
    public record Elevator(long elevatorId, Long buildingId, long activeTaskCount, long openFaultCount,
                           LocalDateTime lastMaintenanceAt, LocalDateTime nextMaintenanceAt,
                           List<Long> taskIds, List<ActiveTask> activeTasks, Archive archive) {}
    public record Archive(List<Operation> operations, List<Part> parts, List<Report> reports, List<File> files) {}
    public record Operation(long taskId, String number, String type, LocalDateTime completedAt, String assessment) {}
    public record Part(long taskId, String number, String name, String quantity, String unit,
                       LocalDateTime recordedAt, String oldSerial, List<String> serials) {}
    public record Report(long taskId, long submission, String number, LocalDateTime savedAt, String decision) {}
    public record File(long taskId, String id, String name, String mime, LocalDateTime created) {}
    public record ActiveTask(long id, String number, String type, String status, String priority,
                             LocalDateTime scheduled, boolean upcomingMaintenance) {}
}
