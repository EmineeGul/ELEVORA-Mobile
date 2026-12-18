package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.ReportDraft;
import com.elevora.mobile.dto.request.Submission;
import com.elevora.mobile.dto.response.ServiceReport;

public interface ReportService {
    ServiceReport read(long id);
    ServiceReport save(long id, ReportDraft draft);
    String snapshot(long id, Submission request, long milliseconds);
}
