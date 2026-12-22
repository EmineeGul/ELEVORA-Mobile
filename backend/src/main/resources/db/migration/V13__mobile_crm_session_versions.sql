ALTER TABLE public.mobil_oturumlar
    ADD COLUMN crm_oturum_surumu BIGINT,
    ADD COLUMN crm_parola_oturum_surumu BIGINT,
    ADD CONSTRAINT ck_ot_crm_versions CHECK (
        (crm_oturum_surumu IS NULL AND crm_parola_oturum_surumu IS NULL) OR
        (crm_oturum_surumu IS NOT NULL AND crm_oturum_surumu >= 0
         AND crm_parola_oturum_surumu IS NOT NULL AND crm_parola_oturum_surumu >= 0)
    );

-- Pre-migration CRM sessions have no authenticated version snapshot. Require login.
UPDATE public.mobil_oturumlar s
SET iptal_tarihi = CURRENT_TIMESTAMP, iptal_nedeni = 'CRM_VERSION_MISSING'
FROM public.kullanicilar u
WHERE u.id = s.kullanici_id AND u.organizasyon_id = s.organizasyon_id
  AND u.crm_kullanici_id IS NOT NULL AND u.parola_hash IS NULL
  AND s.iptal_tarihi IS NULL AND s.sona_erme_tarihi > CURRENT_TIMESTAMP;
