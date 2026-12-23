package com.elevora.mobile.dto.request;

import java.time.LocalDate;
import java.util.Set;
import org.springframework.format.annotation.DateTimeFormat;
import static org.springframework.format.annotation.DateTimeFormat.ISO.DATE;

public record TaskQuery(String search, Status status, String priority, String type, Long customerId,
        DateRange range, @DateTimeFormat(iso = DATE) LocalDate dateFrom,
        @DateTimeFormat(iso = DATE) LocalDate dateTo, Boolean urgent, Boolean dashboardToday,
        Sort sort, Integer page, Integer size) {
    public enum Status { pending, inProgress, approval, completed, cancelled, correction, dashboardPending }
    public enum DateRange { today, week, month, dashboardSummary }
    public enum Sort { priority, scheduled }

    public static final Set<String> TYPES = Set.of(
            "bakim", "ariza", "kontrol", "montaj", "muayene", "ziyaret", "malzeme", "idari", "diger");
    public static final Set<String> PRIORITIES = Set.of("dusuk", "orta", "yuksek", "kritik");
}
