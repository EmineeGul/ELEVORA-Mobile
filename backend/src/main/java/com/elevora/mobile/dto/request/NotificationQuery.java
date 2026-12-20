package com.elevora.mobile.dto.request;

import jakarta.validation.constraints.*;
import java.time.LocalDate;
import org.springframework.format.annotation.DateTimeFormat;

public record NotificationQuery(
        @Size(max=160) String search,
        @Pattern(regexp="tasks|urgent|maintenance|approvals|faults") String category,
        Boolean read,
        @Pattern(regexp="dusuk|orta|yuksek|kritik") String priority,
        @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateFrom,
        @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateTo,
        Boolean actionRequired,
        @Min(0) Integer page, @Min(1) @Max(50) Integer size) {
    public NotificationQuery {
        if (page == null) page = 0;
        if (size == null) size = 20;
    }
}
