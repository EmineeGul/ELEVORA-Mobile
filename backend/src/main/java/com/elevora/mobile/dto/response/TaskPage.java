package com.elevora.mobile.dto.response;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public record TaskPage(List<Task> items, long total, int page, int size, long totalPages, boolean hasNext,
                       Counts counts, long unread, LocalDate companyDate) {
    public record Counts(long all, long pending, long inProgress, long approval, long completed) {}
    public record Task(long id, String number, String title, String type, String status, String priority,
            Long customerId, Long elevatorId, String description, LocalDateTime scheduled, LocalDateTime deadline,
            LocalDateTime completedAt, boolean overdue, Progress progress, String approval) {}
    public record Progress(long answered, long total) {}
}
