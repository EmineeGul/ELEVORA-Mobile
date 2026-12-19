package com.elevora.mobile.service;

import com.elevora.mobile.dto.response.DashboardSummary;
import java.util.List;

public interface DashboardService {
    DashboardSummary summary();
    DashboardSummary.CalendarStats calendarStats();
    List<DashboardSummary.CalendarItem> calendarItems();
}
