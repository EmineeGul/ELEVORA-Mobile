package com.elevora.mobile.dto.request;

import java.time.LocalDate;
import jakarta.validation.constraints.*;

public record HistoryQuery(@Size(max=160) String search,
        @Pattern(regexp="all|pending|correction|completed|cancelled") String status,
        @Pattern(regexp="bakim|ariza|kontrol") String type,
        @Pattern(regexp="SIGNED|UNSIGNED|INVALID|EMPTY") String signature,
        @Positive Long customerId,@Positive Long elevatorId,LocalDate dateFrom,LocalDate dateTo,
        @Pattern(regexp="newest|oldest|updated|priority") String sort,
        @Min(0) Integer page,@Min(1) @Max(50) Integer size,@Size(max=32) String revision) {
    public HistoryQuery {
        if(page==null) page=0;
        if(size==null) size=20;
        if(sort==null) sort="newest";
        if(status==null) status="all";
    }
}
