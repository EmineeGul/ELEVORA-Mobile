package com.elevora.mobile.service.impl;

import com.elevora.mobile.dto.request.CrmWorkEvent;
import com.elevora.mobile.exception.AuthFailure;
import com.elevora.mobile.repository.CrmWorkRepository;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

@Service
@Profile("!bootstrap")
@ConditionalOnProperty(name = "mobile.auth.provider", havingValue = "crm")
public class CrmWorkSync {
    private static final Logger LOG = LoggerFactory.getLogger(CrmWorkSync.class);
    private final CrmWorkRepository repository;
    private final ApplicationEventPublisher events;
    private final RestCrmAuthenticationClient client;

    public CrmWorkSync(CrmWorkRepository repository, ApplicationEventPublisher events, RestCrmAuthenticationClient client) {
        this.repository = repository;
        this.events = events;
        this.client = client;
    }

    record Pending(long organization, UUID key, CrmWorkEvent event) {}

    public void capture(long organization, long person, long task, String operation) {
        var event = repository.snapshot(organization,person,task,operation);
        var key = UUID.randomUUID();
        repository.pending(organization,key,event);
        var pending = new Pending(organization,key,event);
        if ("ONAYA_GONDERILDI".equals(operation) || "REVIZYON_BASLATILDI".equals(operation)) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override public void afterCommit() {
                    if (!deliver(pending)) throw new org.springframework.web.server.ResponseStatusException(
                            org.springframework.http.HttpStatus.BAD_GATEWAY,
                            "Mobil kayıt korundu. CRM aktarımı doğrulanamadı.");
                }
            });
        } else events.publishEvent(pending);
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void send(Pending pending) {
        deliver(pending);
    }

    private boolean deliver(Pending pending) {
        long start = System.nanoTime();
        String failure = null;
        try {
            client.sendWork(pending.event());
        } catch (RuntimeException ex) {
            failure = ex instanceof AuthFailure auth ? "CRM_" + auth.status().value() : "CRM_DELIVERY_FAILED";
            LOG.error("CRM work sync failed org={} task={} event={} code={}",pending.organization(),
                    pending.event().crmTaskId(),pending.event().eventId(),failure);
        }
        try {
            repository.finish(pending.organization(),pending.key(),pending.event(),failure,
                    (System.nanoTime()-start)/1_000_000);
        } catch (RuntimeException ex) {
            LOG.error("CRM work sync audit failed org={} event={} key={}",pending.organization(),
                    pending.event().eventId(),pending.key());
        }
        return failure == null;
    }
}
