package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.response.TaskDetail.WorkTime;
import com.elevora.mobile.repository.TaskRepository.DetailRow;
import java.time.Duration;
import java.time.Instant;
import java.util.Set;

final class WorkTimer {
    private WorkTimer() {}

    static WorkTime at(DetailRow row, Instant now) {
        boolean working = "CALISILIYOR".equals(row.workStatus()) && row.startedAt() != null
                && Set.of("devam_ediyor", "sorun_devam_ediyor").contains(row.task().status());
        // Pre-V8 active tasks only have their original start timestamp.
        Instant since = row.accumulated() == null ? row.startedAt() : row.activeSince();
        long total = row.accumulated() == null ? 0 : row.accumulated();
        boolean running = working && since != null;
        if (running) total += Math.max(0, Duration.between(since, now).toMillis());
        return new WorkTime(total, running, working && !running);
    }
}
