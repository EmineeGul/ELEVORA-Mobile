package com.elevora.mobile.service.impl;

import com.elevora.mobile.config.AttachmentLimits;
import com.elevora.mobile.dto.response.Attachment;
import com.elevora.mobile.dto.response.Attachment.Metadata;
import com.elevora.mobile.dto.response.MaintenanceOperation.Category;
import com.elevora.mobile.repository.*;
import com.elevora.mobile.repository.AttachmentRepository.Entry;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.security.TenantContext;
import com.elevora.mobile.service.*;
import com.elevora.mobile.validation.FileContent;
import java.util.*;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.*;
import org.springframework.web.server.ResponseStatusException;

@Service
@Profile("!bootstrap")
@EnableConfigurationProperties(AttachmentLimits.class)
@Transactional
@PreAuthorize("hasAnyRole('FIELD_PERSONNEL','COMPANY_ADMIN')")
public class AttachmentServiceImpl implements AttachmentService {
    private final TaskRepository tasks;
    private final MaintenanceService maintenance;
    private final FaultService fault;
    private final AttachmentRepository files;
    private final AttachmentStorage storage;
    private final TenantContext tenant;
    private final AttachmentLimits limits;

    public AttachmentServiceImpl(TaskRepository tasks, MaintenanceService maintenance, FaultService fault,
            AttachmentRepository files, AttachmentStorage storage, TenantContext tenant, AttachmentLimits limits) {
        this.tasks = tasks;
        this.maintenance = maintenance;
        this.fault = fault;
        this.files = files;
        this.storage = storage;
        this.tenant = tenant;
        this.limits = limits;
    }

    private record Access(Scope scope, boolean upkeep, Listing listing, List<Entry> entries) {
        Entry find(UUID id) {
            return entries.stream().filter(e -> !e.deleted() && e.file().id().equals(id))
                    .findFirst().orElseThrow(AttachmentServiceImpl::missing);
        }

        void validate(Metadata m, boolean pdf) {
            var allowed = pdf ? Set.of("TEKNIK","TEST","SERVIS","BAKIM_BELGESI","PARCA_BELGESI","DIGER")
                    : upkeep ? Set.of("ONCESI","BAKIM","SONRASI","UYGUNSUZLUK","GENEL","DIGER")
                    : Set.of("MUDAHALE_ONCESI","TESPIT","MUDAHALE","PARCA","MUDAHALE_SONRASI","GENEL","DIGER");
            if (m.category() == null || !allowed.contains(m.category())
                    || m.description() != null && m.description().indexOf(0) >= 0
                    || m.itemId() != null && listing.items().stream().noneMatch(i -> i.id() == m.itemId()))
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
    }

    private Access access(long task, boolean write) {
        var user = tenant.identity();
        var s = new Scope(user.organizationId(), user.userId(), task);
        if (write) {
            files.lockQuota(s);
            if (!tasks.lockAssignedTask(s.organization(), s.person(), task)) throw missing();
        }
        boolean upkeep = "bakim".equals(tasks.detail(s.organization(), s.person(), task)
                .orElseThrow(AttachmentServiceImpl::missing).task().type());
        boolean editable;
        List<Category> categories;
        if (upkeep) {
            var op = maintenance.read(task);
            editable = op.editable();
            categories = op.categories();
        } else {
            var op = fault.read(task);
            editable = op.editable();
            categories = op.categories();
        }
        if (write && !editable) throw conflict();
        var entries = files.entries(s);
        var active = entries.stream().filter(e -> !e.deleted()).map(Entry::file).toList();
        return new Access(s, upkeep, new Listing(editable, limits.bytes(),
                categories.stream().flatMap(c -> c.items().stream()).toList(), active), entries);
    }

    public Listing list(long task) { return access(task, false).listing(); }
    public Attachment get(long task, UUID id) { return access(task, false).find(id).file(); }

    public Content content(long task, UUID id) {
        var e = access(task, false).find(id);
        if (!id.toString().equals(e.key())) throw missing();
        return new Content(e.file().mime(), storage.read(id, e.checksum()));
    }

    public FileContent.Preview preview(long task, UUID id, int page) {
        var original = content(task, id);
        return FileContent.render(original.bytes(), original.mime(), page);
    }

    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public Attachment upload(long task, UUID request, String name, String mime, byte[] data, Metadata m) {
        access(task, false);
        FileContent.validate(name, mime, data, limits.bytes());
        var a = access(task, true);
        boolean pdf = "application/pdf".equals(mime);
        a.validate(m, pdf);
        var hash = FileContent.hash(data);
        for (var e : a.entries()) {
            if (!request.equals(e.request())) continue;
            var f = e.file();
            if (e.deleted() || !hash.equals(e.checksum()) || !name.equals(f.name())
                    || !m.equals(new Metadata(f.category(), f.description(), f.itemId()))) throw conflict();
            return f;
        }
        var active = a.listing().files();
        if (active.stream().filter(f -> f.document() == pdf).count() >= (pdf ? limits.documents() : limits.photos())
                || active.stream().mapToLong(Attachment::size).sum() + data.length > limits.taskBytes()
                || files.usage(a.scope()) + data.length > limits.organizationBytes())
            throw new ResponseStatusException(HttpStatus.valueOf(413));
        var id = UUID.randomUUID();
        storage.put(id, data);
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            public void afterCompletion(int status) {
                if (status == STATUS_ROLLED_BACK) storage.remove(id);
            }
        });
        storage.read(id, hash);
        files.insert(a.scope(), new Attachment(id, name, mime, data.length, null,
                m.category(), m.description(), m.itemId()), request, hash);
        return files.entries(a.scope()).stream().map(Entry::file).filter(f -> f.id().equals(id)).findFirst().orElseThrow();
    }

    @PreAuthorize("hasRole('FIELD_PERSONNEL')")
    public void change(long task, UUID id, Metadata m) {
        var a = access(task, true);
        var f = a.find(id).file();
        if (m != null) a.validate(m, f.document());
        if (!f.document() && f.itemId() != null && (m == null || !f.itemId().equals(m.itemId()))
                && files.required(a.scope(), f.itemId()) && a.listing().files().stream().noneMatch(other ->
                    !other.document() && !other.id().equals(id) && f.itemId().equals(other.itemId()))) throw conflict();
        files.change(a.scope(), f, m);
    }

    private static ResponseStatusException missing() { return new ResponseStatusException(HttpStatus.NOT_FOUND); }
    private static ResponseStatusException conflict() { return new ResponseStatusException(HttpStatus.CONFLICT); }
}
