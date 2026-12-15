package com.elevora.mobile.service.impl;

import com.elevora.mobile.service.AttachmentStorage;
import com.elevora.mobile.validation.FileContent;
import java.io.IOException;
import java.nio.file.*;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

@Component
public class PrivateAttachmentStorage implements AttachmentStorage {
    private final Path root;

    public PrivateAttachmentStorage(@Value("${mobile.files.root:${user.home}/.elevora-mobile/files}") Path root) {
        this.root = root.toAbsolutePath().normalize();
        if (this.root.startsWith(Path.of("").toAbsolutePath())) throw new IllegalArgumentException("mobile.files.root");
    }

    public void put(UUID key, byte[] content) {
        try {
            Files.createDirectories(root);
            var temp = Files.createTempFile(root, "upload-", ".tmp");
            try {
                Files.write(temp, content);
                Files.move(temp, root.resolve(key.toString()));
            } finally {
                Files.deleteIfExists(temp);
            }
        } catch (IOException e) { throw unavailable(); }
    }

    public byte[] read(UUID key, String checksum) {
        try {
            var bytes = Files.readAllBytes(root.resolve(key.toString()));
            if (!FileContent.hash(bytes).equals(checksum)) throw unavailable();
            return bytes;
        } catch (IOException e) { throw unavailable(); }
    }

    public void remove(UUID key) {
        try { Files.deleteIfExists(root.resolve(key.toString())); }
        catch (IOException e) { throw unavailable(); }
    }

    private static ResponseStatusException unavailable() {
        return new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE);
    }
}
