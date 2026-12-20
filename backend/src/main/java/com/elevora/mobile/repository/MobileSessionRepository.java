package com.elevora.mobile.repository;

import com.elevora.mobile.entity.MobileSession;
import org.springframework.data.jpa.repository.*;
import java.util.Optional;
import java.util.UUID;
import java.time.Instant;

public interface MobileSessionRepository extends JpaRepository<MobileSession, UUID> {
    Optional<MobileSession> findByIdAndOrganizationIdAndUserId(UUID id, long organizationId, long userId);

    @Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    Optional<MobileSession> findByRefreshHash(String refreshHash);

    @Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from MobileSession s where s.id = :id and s.organizationId = :organizationId and s.userId = :userId")
    Optional<MobileSession> lock(UUID id, long organizationId, long userId);

    @Modifying
    @Query("""
            update MobileSession s set s.revokedAt = :now, s.revokeReason = 'CRM_ACCESS_CHANGED'
            where s.organizationId = :organizationId and s.userId = :userId and s.revokedAt is null
            """)
    void revokeForUser(long organizationId, long userId, Instant now);

    @Modifying
    @Query("""
            update MobileSession s set s.revokedAt = :now, s.revokeReason = 'PASSWORD_CHANGED'
            where s.organizationId = :organizationId and s.userId = :userId and s.revokedAt is null
            """)
    void revokeAfterPasswordChange(long organizationId, long userId, Instant now);
}
