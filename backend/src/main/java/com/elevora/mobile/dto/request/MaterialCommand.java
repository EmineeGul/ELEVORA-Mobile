package com.elevora.mobile.dto.request;

import java.math.BigDecimal;
import java.util.*;

public record MaterialCommand(UUID requestId, long version, String kind, Long id, Boolean remove,
        Boolean used, Long catalogId, BigDecimal quantity, String unit, String description, Long itemId,
        String reason, String priority, String oldName, String oldBrand, String oldModel, String oldSerial,
        Boolean unreadable, String condition, String disposition, String other, List<String> serials,
        UUID oldPhoto, UUID newPhoto) {
    public MaterialCommand {
        remove = Boolean.TRUE.equals(remove);
        unreadable = Boolean.TRUE.equals(unreadable);
    }
}
