package com.elevora.mobile.dto.response;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public record DashboardSummary(
        LocalDate date, long total, long pending, long inProgress, long completed,
        long unread, long urgentCount, List<Task> urgent, List<Task> today, List<Task> maintenance, long latestUnread) {
    public record CalendarStats(long today, long thisWeek, long upcomingMaintenance, long overdue) {}
    public record CalendarItem(long id, String number, String type, String status, String priority,
                               Long customerId, Long elevatorId, LocalDateTime scheduled,
                               boolean upcoming, boolean urgent, Long overdueSeconds,
                               boolean today, boolean thisWeek, String title, com.elevora.mobile.service.CrmTaskAssetService.Names names) {}

    public record Task(long id, String number, String title, String type, String status,
                       String priority, String description, Long customerId, Long elevatorId,
                       LocalDateTime scheduled, com.elevora.mobile.service.CrmTaskAssetService.Names names) {}
}
