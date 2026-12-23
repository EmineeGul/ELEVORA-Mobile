package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.CrmFieldQuery;
import com.elevora.mobile.dto.response.CrmFieldRecords;
import com.elevora.mobile.service.CrmFieldService;
import java.util.UUID;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class CrmFieldController {
    private final CrmFieldService service;

    public CrmFieldController(CrmFieldService service) { this.service = service; }

    @PostMapping("/internal/crm/reports/{event}/{part}")
    public ResponseEntity<?> report(@RequestBody CrmFieldQuery query, @PathVariable long event, @PathVariable String part) {
        var response = ResponseEntity.ok().cacheControl(CacheControl.noStore());
        if ("summary".equals(part)) return response.body(service.report(query,event));
        var data = service.reportFile(query,event,part);
        return response.header(HttpHeaders.CONTENT_DISPOSITION,"attachment").header("X-Content-Type-Options","nosniff")
                .contentType(MediaType.parseMediaType(data.mime())).body(data.bytes());
    }

    @PostMapping("/internal/crm/review")
    public ResponseEntity<?> review(@RequestBody com.elevora.mobile.dto.request.CrmReview decision) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                .body(java.util.Map.of("submission",service.review(decision)));
    }

    @PostMapping("/internal/crm/field-records")
    public ResponseEntity<CrmFieldRecords> records(@RequestBody CrmFieldQuery query) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.records(query));
    }

    @PostMapping("/internal/crm/field-files/{fileId}")
    public ResponseEntity<byte[]> file(@RequestBody CrmFieldQuery query, @PathVariable UUID fileId) {
        var data = service.content(query,fileId);
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                .header(HttpHeaders.CONTENT_DISPOSITION,"attachment").header("X-Content-Type-Options","nosniff")
                .contentType(MediaType.parseMediaType(data.mime())).body(data.bytes());
    }
}
