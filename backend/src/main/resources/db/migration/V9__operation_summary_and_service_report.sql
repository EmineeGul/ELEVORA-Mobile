CREATE SEQUENCE public.servis_rapor_no_seq;
CREATE TABLE public.servis_raporlari (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    organizasyon_id bigint NOT NULL,
    gorev_id bigint NOT NULL,
    rapor_no text NOT NULL UNIQUE DEFAULT (
        'SR-' || to_char(current_timestamp AT TIME ZONE 'Europe/Istanbul','YYYY') || '-' ||
        to_char(nextval('public.servis_rapor_no_seq'),'FM9999999999999000000')),
    hazirlayan_kullanici_id bigint NOT NULL,
    rapor_aciklamasi varchar(2000) NOT NULL,
    musteri_onerileri varchar(2000) NOT NULL,
    oneri_turleri jsonb NOT NULL CHECK (jsonb_typeof(oneri_turleri)='array'),
    rapor_surumu bigint NOT NULL CHECK (rapor_surumu>0),
    kilit_surumu bigint NOT NULL CHECK (kilit_surumu>0),
    icerik_ozeti varchar(64) NOT NULL,
    beyan_kullanici_id bigint,
    beyan_tarihi timestamptz,
    beyan_icerik_ozeti varchar(64),
    olusturulma_tarihi timestamptz NOT NULL DEFAULT now(),
    guncellenme_tarihi timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organizasyon_id,gorev_id),
    FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id),
    FOREIGN KEY (organizasyon_id,hazirlayan_kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id),
    FOREIGN KEY (organizasyon_id,beyan_kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id),
    CHECK (num_nonnulls(beyan_kullanici_id,beyan_tarihi,beyan_icerik_ozeti) IN (0,3)
       AND beyan_icerik_ozeti IS NOT DISTINCT FROM
           CASE WHEN beyan_kullanici_id IS NOT NULL THEN icerik_ozeti END)
);
CREATE INDEX ix_rapor_hazirlayan ON public.servis_raporlari(organizasyon_id,hazirlayan_kullanici_id);
