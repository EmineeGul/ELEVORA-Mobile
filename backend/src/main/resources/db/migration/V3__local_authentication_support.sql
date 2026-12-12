ALTER TABLE public.organizasyonlar ALTER COLUMN crm_organizasyon_id DROP NOT NULL;

ALTER TABLE public.kullanicilar
    ALTER COLUMN crm_kullanici_id DROP NOT NULL,
    ADD COLUMN parola_hash VARCHAR(60),
    ADD COLUMN unvan VARCHAR(100),
    ADD CONSTRAINT ck_kul_local_credentials CHECK (
        parola_hash IS NULL OR (eposta IS NOT NULL AND btrim(eposta) <> '' AND
            parola_hash ~ '^\$2[aby]\$[0-9]{2}\$[./A-Za-z0-9]{53}$')
    );

CREATE UNIQUE INDEX uq_kul_local_email
    ON public.kullanicilar (lower(btrim(eposta))) WHERE parola_hash IS NOT NULL;
