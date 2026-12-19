package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.TaskQuery;
import com.elevora.mobile.dto.response.CalendarTask;
import com.elevora.mobile.dto.response.CustomerSummary;
import com.elevora.mobile.dto.response.CustomerDetail;
import com.elevora.mobile.dto.response.TaskPage;
import com.elevora.mobile.dto.response.TaskDetail;
import java.time.LocalDate;
import java.util.List;

public interface TaskService {
    TaskPage list(TaskQuery query);
    List<CalendarTask> calendar(LocalDate startDate, LocalDate endDate);
    TaskPage assignedFaultOperations(int page);
    TaskDetail assignedFaultDetail(long taskId);
    TaskDetail startAssignedFault(long taskId);
    TaskDetail.HistoryPage assignedFaultHistory(long taskId, int page);
    List<Long> customers(String search);
    List<CustomerSummary> customerSummaries();
    CustomerDetail customerDetail(long customerId);
    TaskDetail detail(long taskId);
    TaskDetail start(long taskId);
    TaskDetail.HistoryPage history(long taskId, int page);
}
