package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.TaskQuery;
import com.elevora.mobile.dto.response.TaskPage;
import com.elevora.mobile.dto.response.TaskDetail;
import java.util.List;

public interface TaskService {
    TaskPage list(TaskQuery query);
    List<Long> customers(String search);
    TaskDetail detail(long taskId);
    TaskDetail start(long taskId);
    TaskDetail.HistoryPage history(long taskId, int page);
}
