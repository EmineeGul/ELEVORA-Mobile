package com.elevora.mobile.controller;

import com.elevora.mobile.dto.response.Performance;
import com.elevora.mobile.service.PerformanceService;
import java.time.LocalDate;
import org.springframework.context.annotation.Profile;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.*;
import org.springframework.util.MultiValueMap;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@Profile("!bootstrap")
public class PerformanceController {
    private final PerformanceService service;

    public PerformanceController(PerformanceService service) {
        this.service = service;
    }

    @GetMapping("/api/performance/me")
    public ResponseEntity<Performance> me(@RequestParam("period") String period,
            @RequestParam(value = "date", required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date,
            @RequestParam MultiValueMap<String, String> params) {
        if (!java.util.Set.of("period", "date").containsAll(params.keySet())
                || params.values().stream().anyMatch(values -> values.size() != 1)
                || (params.containsKey("date") && (date == null || !date.toString().equals(params.getFirst("date"))
                    || date.getYear() < 1 || date.getYear() > 9999))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.me(period, date));
    }
}
