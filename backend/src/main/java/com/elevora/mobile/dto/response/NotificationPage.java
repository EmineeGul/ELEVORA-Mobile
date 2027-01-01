package com.elevora.mobile.dto.response;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.OffsetDateTime;
import java.util.List;

public record NotificationPage(List<Item> items, Counts counts, long filteredTotal,
        int page, boolean hasMore, LocalDate today) {
    public record ReadStatus(boolean read, String readAt, long unread) {}
    public record Counts(long total, long unread, Long urgent, Long actionRequired, long confirmedUrgent, long latestUnread) {}

    public static String timestamp(OffsetDateTime value) {
        return DateTimeFormatter.ISO_OFFSET_DATE_TIME.format(value);
    }

    public record Item(long id, String type, String title, String message, String priority,
            String createdAt, boolean read, String readAt, Long taskId,
            String taskNumber, String taskTitle, Long customerId,
            Boolean urgent, Boolean actionRequired,
            @com.fasterxml.jackson.annotation.JsonIgnore Long crmTaskId,
            @com.fasterxml.jackson.annotation.JsonIgnore Long elevatorId,
            com.elevora.mobile.service.CrmTaskAssetService.Names names) {
        public Item withLabels(com.elevora.mobile.service.CrmTaskAssetService.Labels labels) {
            return new Item(id, type, title, message, priority, createdAt, read, readAt, taskId,
                    taskNumber, taskTitle, customerId, urgent, actionRequired, crmTaskId, elevatorId,
                    labels.forTask(crmTaskId, customerId, elevatorId));
        }
        public String getRelatedRecordType() { return taskId == null ? null : "TASK"; }
        public Long getRelatedRecordId() { return taskId; }
    }
}
