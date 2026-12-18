ALTER TABLE public.gorevler
    ADD COLUMN birikmis_sure_ms BIGINT CHECK (birikmis_sure_ms >= 0),
    ADD COLUMN aktif_baslangic TIMESTAMPTZ;

ALTER TABLE public.onay_islemleri DROP CONSTRAINT ck_ony_3, DROP CONSTRAINT ck_ony_4,
    ADD CONSTRAINT ck_ony_3 CHECK (onay_durumu IN
        ('YEREL_BEKLIYOR','CRM_BEKLIYOR','CRM_ONAY','CRM_IADE','GECERSIZ','YEREL_ONAY','YEREL_IADE')),
    ADD CONSTRAINT ck_ony_4 CHECK ((onay_durumu IN ('CRM_ONAY','CRM_IADE','YEREL_ONAY','YEREL_IADE'))
        = (degerlendirme_tarihi IS NOT NULL));
