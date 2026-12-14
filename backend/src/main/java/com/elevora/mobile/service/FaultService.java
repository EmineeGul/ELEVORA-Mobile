package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.FaultServiceDraft;
import com.elevora.mobile.dto.response.FaultServiceOperation;

public interface FaultService {
    FaultServiceOperation open(long taskId);
    FaultServiceOperation read(long taskId);
    FaultServiceOperation save(long taskId, FaultServiceDraft draft);
    FaultServiceOperation.Readiness readiness(long taskId);
}
