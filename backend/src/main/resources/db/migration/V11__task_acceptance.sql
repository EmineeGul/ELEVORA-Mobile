ALTER TABLE public.gorevler
    ADD COLUMN crm_atama_id BIGINT,
    ADD COLUMN kabul_eden_id BIGINT,
    ADD COLUMN kabul_tarihi TIMESTAMPTZ,
    ADD CONSTRAINT fk_gorev_kabul_eden FOREIGN KEY (organizasyon_id, kabul_eden_id)
        REFERENCES public.kullanicilar (organizasyon_id, id),
    ADD CONSTRAINT ck_gorev_kabul CHECK (
        (kabul_eden_id IS NULL AND kabul_tarihi IS NULL) OR
        (kabul_eden_id IS NOT NULL AND kabul_tarihi IS NOT NULL AND atanan_kullanici_id IS NOT NULL
            AND kabul_eden_id = atanan_kullanici_id AND crm_atama_id IS NOT NULL)
    );
