package com.elevora.mobile.service.impl;

import com.elevora.mobile.config.AttachmentLimits;
import com.elevora.mobile.repository.AttachmentRepository;
import com.elevora.mobile.service.AttachmentStorage;
import org.springframework.context.annotation.Profile;
import org.springframework.scheduling.annotation.*;
import org.springframework.stereotype.Component;

@Component
@Profile("!bootstrap")
@EnableScheduling
public class AttachmentCleanup {
    private final AttachmentRepository repository;
    private final AttachmentStorage storage;
    private final AttachmentLimits limits;

    public AttachmentCleanup(AttachmentRepository repository, AttachmentStorage storage, AttachmentLimits limits) {
        this.repository = repository;
        this.storage = storage;
        this.limits = limits;
    }

    @Scheduled(fixedDelayString="PT1H", initialDelayString="PT1M")
    public void purge() {
        for (var id : repository.expired(limits.retentionDays())) {
            storage.remove(id);
            repository.cleaned(id);
        }
    }
}
