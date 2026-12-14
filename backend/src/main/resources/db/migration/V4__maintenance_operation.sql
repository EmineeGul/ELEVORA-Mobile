ALTER TABLE bakim_formlari
    ALTER COLUMN crm_bakim_id DROP NOT NULL,
    ADD COLUMN taslak_kilit_surumu BIGINT NOT NULL DEFAULT 0 CHECK (taslak_kilit_surumu >= 0),
    ADD COLUMN mobil_taslak JSONB NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(mobil_taslak) = 'object');

ALTER TABLE kontrol_listesi_maddeleri
    ADD COLUMN uygulanamaz_izinli BOOLEAN NOT NULL DEFAULT false;

ALTER TABLE kontrol_listesi_cevaplari
    ADD COLUMN bakim_ayrintilari JSONB NOT NULL DEFAULT '{}'::jsonb
        CHECK (jsonb_typeof(bakim_ayrintilari) = 'object');
