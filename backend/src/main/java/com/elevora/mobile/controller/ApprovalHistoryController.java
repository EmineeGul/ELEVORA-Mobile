package com.elevora.mobile.controller;

import com.elevora.mobile.dto.request.HistoryQuery;
import com.elevora.mobile.dto.response.ApprovalPage;
import com.elevora.mobile.service.ApprovalHistoryService;
import jakarta.validation.Valid;
import org.springframework.context.annotation.Profile;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import tools.jackson.databind.JsonNode;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks")
public class ApprovalHistoryController {
    private final ApprovalHistoryService history;
    public ApprovalHistoryController(ApprovalHistoryService history) { this.history=history; }

    @GetMapping("/history")
    public ApprovalPage list(@Valid @ModelAttribute HistoryQuery query) { return history.list(query,false); }

    @GetMapping("/history/statistics")
    public JsonNode statistics(@Valid @ModelAttribute HistoryQuery query) { return history.list(query,true).counts(); }

    @GetMapping("/history/options")
    public JsonNode options(@RequestParam String field,@RequestParam(defaultValue="") String search) {
        return history.options(field,search);
    }

    @GetMapping(value="/{id}/history",params="timeline=true")
    public ApprovalPage.Section timeline(@PathVariable long id,@RequestParam(defaultValue="0") int page) {
        return history.section(id,page,true);
    }

    @GetMapping({"/{id}/approval-history","/{id}/reports"})
    public ApprovalPage.Section reviews(@PathVariable long id,@RequestParam(defaultValue="0") int page) {
        return history.section(id,page,false);
    }

    @GetMapping("/{id}/reports/{submission}")
    public JsonNode report(@PathVariable long id,@PathVariable long submission) {
        return history.report(id,submission);
    }

    @GetMapping("/{id}/reports/{submission}/pdf")
    public ResponseEntity<byte[]> pdf(@PathVariable long id,@PathVariable long submission,
            @RequestParam(required=false) String decision) {
        var file=history.pdf(id,submission,decision);
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).contentType(MediaType.APPLICATION_PDF)
            .header(HttpHeaders.CONTENT_DISPOSITION,ContentDisposition.attachment().filename(file.name()).build().toString())
            .contentLength(file.bytes().length).body(file.bytes());
    }
}
