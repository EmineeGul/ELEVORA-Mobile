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

    @Modifying
    @Query(value = """
            INSERT INTO public.mobil_kullanilmis_refresh_tokenlar (token_hash, oturum_id)
            VALUES (:hash, :sessionId)
            """, nativeQuery = true)
    void recordConsumedHash(String hash, UUID sessionId);

    @Modifying
    @Query(value = """
            UPDATE public.mobil_oturumlar
            SET iptal_tarihi = :now, iptal_nedeni = 'REFRESH_TOKEN_REUSE'
            WHERE id = (SELECT oturum_id FROM public.mobil_kullanilmis_refresh_tokenlar
                        WHERE token_hash = :hash)
              AND iptal_tarihi IS NULL AND sona_erme_tarihi > :now
            """, nativeQuery = true)
    int revokeByConsumedHash(String hash, Instant now);

    // Sliding expiration: retain every consumed hash until the entire chain is inactive.
    @Modifying
    @Query(value = """
            DELETE FROM public.mobil_kullanilmis_refresh_tokenlar
            WHERE token_hash IN (
                SELECT h.token_hash FROM public.mobil_kullanilmis_refresh_tokenlar h
                JOIN public.mobil_oturumlar s ON s.id = h.oturum_id
                WHERE s.iptal_tarihi IS NOT NULL OR s.sona_erme_tarihi <= :now
                LIMIT 500 FOR UPDATE OF h SKIP LOCKED
            )
            """, nativeQuery = true)
    void purgeInactiveHistory(Instant now);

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
            update MobileSession s set s.revokedAt = :now, s.revokeReason = 'CRM_ACCESS_CHANGED'
            where s.id = :id and s.revokedAt is null
            """)
    void revokeCrmSession(UUID id, Instant now);

    @Modifying
    @Query("""
            update MobileSession s set s.revokedAt = :now, s.revokeReason = 'PASSWORD_CHANGED'
            where s.organizationId = :organizationId and s.userId = :userId and s.revokedAt is null
            """)
    void revokeAfterPasswordChange(long organizationId, long userId, Instant now);
}
