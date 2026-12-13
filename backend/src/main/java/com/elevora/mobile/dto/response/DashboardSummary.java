package com.elevora.mobile.dto.response;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public record DashboardSummary(
        LocalDate date, long total, long pending, long inProgress, long completed,
        long unread, long urgentCount, List<Task> urgent, List<Task> today, List<Task> maintenance) {
    public record Task(long id, String number, String title, String type, String status,
                       String priority, String description, Long customerId, Long elevatorId,
                       LocalDateTime scheduled) {}
}
