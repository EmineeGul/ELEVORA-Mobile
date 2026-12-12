package com.elevora.mobile.repository;

import com.elevora.mobile.entity.UserRole;
import org.springframework.data.jpa.repository.*;
import java.util.Optional;

public interface UserRoleRepository extends JpaRepository<UserRole, UserRole.Key> {
    Optional<UserRole> findByOrganizationIdAndUserId(long organizationId, long userId);

    @Modifying
    @Query(value = """
            INSERT INTO public.kullanici_rolleri (organizasyon_id, kullanici_id, rol_id)
            VALUES (:organizationId, :userId, :roleId)
            ON CONFLICT (organizasyon_id, kullanici_id) DO UPDATE SET
                rol_id = EXCLUDED.rol_id, atanma_tarihi = CURRENT_TIMESTAMP
            WHERE kullanici_rolleri.rol_id <> EXCLUDED.rol_id
            """, nativeQuery = true)
    void assign(long organizationId, long userId, long roleId);
}
