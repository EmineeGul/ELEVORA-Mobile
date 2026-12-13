package com.elevora.mobile.mapper;

import com.elevora.mobile.dto.response.DashboardSummary.Task;
import com.elevora.mobile.repository.DashboardRepository.TaskRow;
import java.time.ZoneId;
import org.springframework.stereotype.Component;

@Component
public class DashboardMapper {
    public Task task(TaskRow row, ZoneId zone) {
        var scheduled = row.getScheduled();
        return new Task(row.getId(), row.getNumber(), row.getTitle(), row.getType(), row.getStatus(),
                row.getPriority(), row.getDescription(), row.getCustomerId(), row.getElevatorId(),
                scheduled == null ? null : scheduled.atZone(zone).toLocalDateTime());
    }
}
