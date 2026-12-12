package com.elevora.mobile.repository;

import com.elevora.mobile.entity.MobileUser;
import org.springframework.data.jpa.repository.*;
import java.util.Optional;

public interface MobileUserRepository extends JpaRepository<MobileUser, Long> {
    Optional<MobileUser> findByOrganizationIdAndCrmId(long organizationId, long crmId);
    Optional<MobileUser> findByOrganizationIdAndId(long organizationId, long id);
}
