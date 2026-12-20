package com.elevora.mobile.repository;

import com.elevora.mobile.entity.MobileUser;
import org.springframework.data.jpa.repository.*;
import java.util.Optional;

public interface MobileUserRepository extends JpaRepository<MobileUser, Long> {
    @Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("""
            select u from MobileUser u
            where u.passwordHash is not null and lower(trim(u.email)) = lower(trim(:email))
            """)
    Optional<MobileUser> lockLocalByEmail(String email);

    @Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("select u from MobileUser u where u.organizationId = :organizationId and u.id = :userId")
    Optional<MobileUser> lockForPasswordChange(long organizationId, long userId);

    Optional<MobileUser> findByOrganizationIdAndCrmId(long organizationId, long crmId);
    Optional<MobileUser> findByOrganizationIdAndId(long organizationId, long id);
}
