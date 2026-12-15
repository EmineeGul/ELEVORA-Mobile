package com.elevora.mobile.dto.response;

import java.time.Instant;
import java.util.UUID;

public record Attachment(UUID id, String name, String mime, long size, Instant created, String category,
                         String description, Long itemId) {
    public boolean document() { return "application/pdf".equals(mime); }
    public record Metadata(String category, String description, Long itemId) {}
}
