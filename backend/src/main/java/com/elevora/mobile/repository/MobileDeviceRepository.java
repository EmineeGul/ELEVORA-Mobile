package com.elevora.mobile.repository;

import com.elevora.mobile.entity.MobileDevice;
import org.springframework.data.jpa.repository.*;
import java.util.Optional;

public interface MobileDeviceRepository extends JpaRepository<MobileDevice, Long> {
    Optional<MobileDevice> findByOrganizationIdAndUserIdAndIdentifier(long organizationId, long userId, String identifier);
    Optional<MobileDevice> findByOrganizationIdAndUserIdAndId(long organizationId, long userId, long id);
}
