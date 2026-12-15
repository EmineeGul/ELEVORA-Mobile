package com.elevora.mobile.service;

import com.elevora.mobile.dto.response.Attachment;
import com.elevora.mobile.dto.response.Attachment.Metadata;
import com.elevora.mobile.dto.response.MaintenanceOperation.Item;
import com.elevora.mobile.validation.FileContent.Preview;
import java.util.*;

public interface AttachmentService {
    record Listing(boolean editable, long limit, List<Item> items, List<Attachment> files) {}
    record Content(String mime, byte[] bytes) {}
    Listing list(long task);
    Attachment get(long task, UUID id);
    Content content(long task, UUID id);
    Preview preview(long task, UUID id, int page);
    Attachment upload(long task, UUID request, String name, String mime, byte[] data, Metadata metadata);
    void change(long task, UUID id, Metadata metadata);
}
