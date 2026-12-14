package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.MaintenanceDraft;
import com.elevora.mobile.dto.response.MaintenanceOperation;

public interface MaintenanceService {
    MaintenanceOperation open(long taskId);
    MaintenanceOperation read(long taskId);
    MaintenanceOperation save(long taskId, MaintenanceDraft draft);
    MaintenanceOperation.Readiness readiness(long taskId);
}
