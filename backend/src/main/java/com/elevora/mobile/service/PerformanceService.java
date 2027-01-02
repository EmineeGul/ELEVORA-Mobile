package com.elevora.mobile.service;

import com.elevora.mobile.dto.response.Performance;
import java.time.LocalDate;

public interface PerformanceService {
    Performance me(String period, LocalDate date);
}
