package com.elevora.mobile.dto.response;

import java.time.LocalDateTime;
import java.util.List;

public record TaskDetail(TaskPage.Task task, String technician, Planning planning, String correction,
                         List<String> checklist, List<Photo> photos, HistoryPage history, Action action, long unread,
                         WorkTime workTime, Long maintenancePlanId, Relations relations) {
    public record Relations(String customerName, String customerPhone, String customerAddress,
                            Long buildingId, String buildingName, String elevatorCode, String brand,
                            String model, String elevatorLocationAddress) {
        @Override public String toString() { return "Relations"; }
    }
    public record WorkTime(long milliseconds, boolean running, boolean paused) {}
    public enum Action { START, CONTINUE, CONTINUE_INTERVENTION, REPORT, CORRECT, COMPLETED, RECORDS, NONE }
    public record Planning(LocalDateTime createdAt, LocalDateTime startedAt, Long acceptanceVersion,
                           LocalDateTime acceptedAt) {
        public Planning(LocalDateTime createdAt, LocalDateTime startedAt) {
            this(createdAt, startedAt, null, null);
        }
    }
    public record Photo(long id, String name, String mimeType, long bytes) {}
    public record HistoryPage(List<History> items, int page, boolean hasNext) {}
    public record History(long id, String operation, String actor, LocalDateTime occurredAt,
                          String fromStatus, String toStatus, String description) {}
}
