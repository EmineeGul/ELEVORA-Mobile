package com.elevora.mobile.service;

import com.elevora.mobile.dto.response.Approval;
import com.elevora.mobile.dto.response.TaskDetail;
import java.util.List;

public interface WorkflowService {
    enum Action { PAUSE, RESUME, SUBMIT, REVISE }
    TaskDetail transition(long id, Action action, com.elevora.mobile.dto.request.Submission request);
    List<Approval> pending();
    void decide(long approval, String revision);
    boolean approvalNotifications();
    void saveApprovalNotifications(boolean enabled);
}
