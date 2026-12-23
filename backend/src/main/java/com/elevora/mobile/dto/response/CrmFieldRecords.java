package com.elevora.mobile.dto.response;

import java.util.List;
import java.util.Map;
import java.util.UUID;

public record CrmFieldRecords(List<File> changed, List<UUID> removed, long materialVersion,
                              List<Map<String, Object>> materials, com.elevora.mobile.dto.request.CrmWorkEvent recovery) {
    public record File(Attachment file, String revision) {}
}
