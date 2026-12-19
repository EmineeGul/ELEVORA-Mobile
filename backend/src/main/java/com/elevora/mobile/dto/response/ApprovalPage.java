package com.elevora.mobile.dto.response;

import java.time.LocalDate;
import tools.jackson.databind.JsonNode;

public record ApprovalPage(JsonNode items,JsonNode counts,long total,int page,boolean hasNext,
        String revision,long unread,LocalDate companyDate) {
    public record Section(JsonNode items,boolean hasNext) {}
    public record Pdf(String name,byte[] bytes) {}
}
