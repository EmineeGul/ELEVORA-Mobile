package com.elevora.mobile.service;

import com.elevora.mobile.dto.request.CrmFieldQuery;
import com.elevora.mobile.dto.response.CrmFieldRecords;
import java.util.UUID;

public interface CrmFieldService {
    CrmFieldRecords records(CrmFieldQuery query);
    AttachmentService.Content content(CrmFieldQuery query, UUID fileId);
    tools.jackson.databind.JsonNode report(CrmFieldQuery query, long event);
    AttachmentService.Content reportFile(CrmFieldQuery query, long event, String part);
    long review(com.elevora.mobile.dto.request.CrmReview decision);
}
