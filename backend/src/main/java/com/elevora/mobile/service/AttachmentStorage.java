package com.elevora.mobile.service;

import java.util.UUID;

public interface AttachmentStorage {
    void put(UUID key, byte[] content);
    byte[] read(UUID key, String checksum);
    void remove(UUID key);
}
