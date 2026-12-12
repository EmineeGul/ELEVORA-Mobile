package com.elevora.mobile.repository;

import com.elevora.mobile.entity.Organization;
import org.springframework.data.jpa.repository.*;
import java.util.Optional;

public interface OrganizationRepository extends JpaRepository<Organization, Long> {
    @Modifying
    @Query(value = """
            INSERT INTO public.organizasyonlar
                (crm_organizasyon_id, firma_adi, aktif_mi, zaman_dilimi, son_senkronizasyon_tarihi)
            VALUES (:crmId, :name, true, :zone, CURRENT_TIMESTAMP)
            ON CONFLICT (crm_organizasyon_id) DO UPDATE SET
                firma_adi = EXCLUDED.firma_adi, aktif_mi = true, zaman_dilimi = EXCLUDED.zaman_dilimi,
                son_senkronizasyon_tarihi = CURRENT_TIMESTAMP, guncellenme_tarihi = CURRENT_TIMESTAMP
            """, nativeQuery = true)
    void synchronize(long crmId, String name, String zone);

    Optional<Organization> findByCrmId(long crmId);
}
