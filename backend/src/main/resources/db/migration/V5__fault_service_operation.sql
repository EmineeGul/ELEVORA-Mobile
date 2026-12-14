ALTER TABLE public.gorevler ALTER COLUMN crm_gorev_id DROP NOT NULL;

ALTER TABLE public.ariza_mudahale_formlari
    ALTER COLUMN crm_destek_id DROP NOT NULL,
    ADD COLUMN taslak_kilit_surumu BIGINT NOT NULL DEFAULT 0 CHECK (taslak_kilit_surumu >= 0),
    ADD COLUMN mobil_taslak JSONB NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(mobil_taslak) = 'object');

ALTER TABLE public.kontrol_listesi_maddeleri ADD COLUMN guvenlik_kontrolu BOOLEAN;
