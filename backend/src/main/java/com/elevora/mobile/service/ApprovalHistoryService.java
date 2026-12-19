package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.HistoryQuery;
import com.elevora.mobile.dto.response.ApprovalPage;
import tools.jackson.databind.JsonNode;

public interface ApprovalHistoryService {
    ApprovalPage list(HistoryQuery query,boolean statistics);
    JsonNode options(String field,String search);
    ApprovalPage.Section section(long id,int page,boolean timeline);
    JsonNode report(long id,long submission);
    ApprovalPage.Pdf pdf(long id,long submission,String decision);
}
