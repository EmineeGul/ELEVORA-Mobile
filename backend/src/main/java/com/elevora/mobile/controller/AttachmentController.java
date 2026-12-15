package com.elevora.mobile.controller;

import com.elevora.mobile.dto.response.Attachment;
import com.elevora.mobile.dto.response.Attachment.Metadata;
import com.elevora.mobile.service.AttachmentService;
import java.io.IOException;
import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@Profile("!bootstrap")
@RequestMapping("/api/tasks/{task}/attachments")
public class AttachmentController {
    private final AttachmentService service;
    public AttachmentController(AttachmentService service) { this.service = service; }

    @GetMapping
    public AttachmentService.Listing list(@PathVariable long task) { return service.list(task); }

    @GetMapping("/{id}")
    public Attachment get(@PathVariable long task, @PathVariable UUID id) { return service.get(task, id); }

    @PostMapping(consumes=MediaType.MULTIPART_FORM_DATA_VALUE)
    public Attachment add(@PathVariable long task, @RequestPart MultipartFile file,
            @RequestParam UUID requestId, @RequestParam String category,
            @RequestParam(required=false) String description, @RequestParam(required=false) Long itemId) throws IOException {
        return service.upload(task, requestId, file.getOriginalFilename(), file.getContentType(),
                file.getBytes(), new Metadata(category, description, itemId));
    }

    @PatchMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void update(@PathVariable long task, @PathVariable UUID id, @RequestBody Metadata metadata) {
        service.change(task, id, metadata);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable long task, @PathVariable UUID id) { service.change(task, id, null); }

    @GetMapping("/{id}/content")
    public ResponseEntity<byte[]> content(@PathVariable long task, @PathVariable UUID id) {
        var data = service.content(task, id);
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                .header("Content-Disposition","attachment").contentType(MediaType.parseMediaType(data.mime())).body(data.bytes());
    }

    @GetMapping("/{id}/preview")
    public ResponseEntity<byte[]> preview(@PathVariable long task, @PathVariable UUID id,
            @RequestParam(defaultValue="0") int page) {
        var data = service.preview(task, id, page);
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).contentType(MediaType.IMAGE_PNG)
                .header("X-Pages", Integer.toString(data.pages())).body(data.bytes());
    }
}
