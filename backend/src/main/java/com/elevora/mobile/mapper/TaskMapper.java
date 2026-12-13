package com.elevora.mobile.mapper;

import com.elevora.mobile.dto.response.TaskPage;
import com.elevora.mobile.dto.response.TaskDetail;
import com.elevora.mobile.repository.TaskRepository;
import com.elevora.mobile.repository.TaskRepository.Row;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import org.springframework.stereotype.Component;

@Component
public class TaskMapper {
    public TaskPage.Task toTask(Row row, ZoneId zone, boolean overdue) {
        var progress = row.itemCount() == 0 ? null : new TaskPage.Progress(row.answered(), row.itemCount());
        return new TaskPage.Task(row.id(), row.number(), row.title(), row.type(), row.status(), row.priority(),
                row.customerId(), row.elevatorId(), row.description(), local(row.scheduled(), zone),
                local(row.deadline(), zone), local(row.completedAt(), zone), overdue, progress, row.approval());
    }

    public TaskDetail.Planning planning(TaskRepository.DetailRow row, ZoneId zone) {
        return new TaskDetail.Planning(local(row.createdAt(), zone), local(row.startedAt(), zone));
    }

    public TaskDetail.History history(TaskRepository.HistoryRow row, ZoneId zone) {
        return new TaskDetail.History(row.id(), row.operation(), row.actor(), local(row.occurredAt(), zone),
                row.fromStatus(), row.toStatus(), row.description());
    }

    public TaskDetail.Photo photo(TaskRepository.PhotoRow row) {
        return new TaskDetail.Photo(row.id(), row.name(), row.mimeType(), row.bytes());
    }

    private static LocalDateTime local(Instant instant, ZoneId zone) {
        return instant == null ? null : LocalDateTime.ofInstant(instant, zone);
    }
}
