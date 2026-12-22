package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.CrmAssignmentReference;

public interface CrmAssignmentService {
    void receive(CrmAssignmentReference reference);
    void accept(long taskId, long version);
    void verifyOwner(long taskId);
}
