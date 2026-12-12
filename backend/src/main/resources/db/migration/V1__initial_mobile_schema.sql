-- PDD-004: PDD-003 tasarimindan uretilen baslangic semasi
-- Flyway migration: transaction Flyway tarafindan yonetilir.

CREATE TABLE public.organizasyonlar (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    crm_organizasyon_id BIGINT NOT NULL,
    firma_adi VARCHAR(240) NOT NULL,
    aktif_mi BOOLEAN DEFAULT false NOT NULL,
    zaman_dilimi VARCHAR(64) NOT NULL,
    son_senkronizasyon_tarihi TIMESTAMPTZ,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncellenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_organizasyonlar PRIMARY KEY (id),
    CONSTRAINT uq_org_1 UNIQUE (crm_organizasyon_id)
);

CREATE TABLE public.kullanicilar (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    crm_kullanici_id BIGINT NOT NULL,
    ad VARCHAR(100) NOT NULL,
    soyad VARCHAR(100) NOT NULL,
    eposta VARCHAR(254),
    telefon VARCHAR(32),
    profil_fotografi_referansi VARCHAR(512),
    aktif_mi BOOLEAN DEFAULT false NOT NULL,
    mobil_erisim_aktif_mi BOOLEAN DEFAULT false NOT NULL,
    crm_oturum_surumu BIGINT,
    son_giris_tarihi TIMESTAMPTZ,
    son_senkronizasyon_tarihi TIMESTAMPTZ,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncellenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_kullanicilar PRIMARY KEY (id),
    CONSTRAINT uq_kul_1 UNIQUE (organizasyon_id,crm_kullanici_id),
    CONSTRAINT uq_kul_2 UNIQUE (organizasyon_id,id)
);

CREATE TABLE public.roller (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    rol_kodu VARCHAR(32) NOT NULL,
    rol_adi VARCHAR(80) NOT NULL,
    aciklama TEXT,
    CONSTRAINT pk_roller PRIMARY KEY (id),
    CONSTRAINT uq_rol_1 UNIQUE (rol_kodu),
    CONSTRAINT ck_rol_1 CHECK (rol_kodu IN ('COMPANY_ADMIN','FIELD_PERSONNEL'))
);

CREATE TABLE public.kullanici_rolleri (
    organizasyon_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    rol_id BIGINT NOT NULL,
    atanma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_kullanici_rolleri PRIMARY KEY (organizasyon_id, kullanici_id, rol_id),
    CONSTRAINT uq_kr_1 UNIQUE (organizasyon_id,kullanici_id)
);

CREATE TABLE public.mobil_oturumlar (
    id UUID NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    cihaz_id BIGINT NOT NULL,
    refresh_token_hash VARCHAR(128) NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    son_etkinlik_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sona_erme_tarihi TIMESTAMPTZ NOT NULL,
    iptal_tarihi TIMESTAMPTZ,
    iptal_nedeni VARCHAR(64),
    CONSTRAINT pk_mobil_oturumlar PRIMARY KEY (id),
    CONSTRAINT uq_ot_1 UNIQUE (refresh_token_hash),
    CONSTRAINT ck_ot_1 CHECK (sona_erme_tarihi > olusturulma_tarihi),
    CONSTRAINT ck_ot_2 CHECK ((iptal_tarihi IS NULL) = (iptal_nedeni IS NULL))
);

CREATE TABLE public.mobil_cihazlar (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    cihaz_kimligi VARCHAR(128) NOT NULL,
    cihaz_adi VARCHAR(120),
    platform VARCHAR(8) NOT NULL,
    isletim_sistemi_surumu VARCHAR(40),
    uygulama_surumu VARCHAR(40),
    bildirim_tokeni BYTEA,
    aktif_mi BOOLEAN DEFAULT false NOT NULL,
    son_etkinlik_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_mobil_cihazlar PRIMARY KEY (id),
    CONSTRAINT uq_cih_1 UNIQUE (organizasyon_id,kullanici_id,cihaz_kimligi),
    CONSTRAINT uq_cih_2 UNIQUE (organizasyon_id,kullanici_id,id),
    CONSTRAINT ck_cih_1 CHECK (platform IN ('ANDROID','IOS'))
);

CREATE TABLE public.gorevler (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    crm_gorev_id BIGINT NOT NULL,
    crm_musteri_id BIGINT,
    crm_asansor_id BIGINT,
    crm_bakim_id BIGINT,
    crm_destek_id BIGINT,
    atanan_kullanici_id BIGINT,
    gorev_no VARCHAR(64) NOT NULL,
    baslik VARCHAR(240) NOT NULL,
    aciklama TEXT,
    gorev_turu VARCHAR(16) NOT NULL,
    oncelik VARCHAR(8) NOT NULL,
    crm_durumu VARCHAR(24) NOT NULL,
    mobil_durumu VARCHAR(32) DEFAULT 'TASLAK' NOT NULL,
    crm_version BIGINT NOT NULL,
    planlanan_baslangic TIMESTAMPTZ,
    son_tarih TIMESTAMPTZ,
    baslama_tarihi TIMESTAMPTZ,
    bitis_tarihi TIMESTAMPTZ,
    son_senkronizasyon_tarihi TIMESTAMPTZ NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncellenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_gorevler PRIMARY KEY (id),
    CONSTRAINT uq_gor_1 UNIQUE (organizasyon_id,crm_gorev_id),
    CONSTRAINT uq_gor_2 UNIQUE (organizasyon_id,id),
    CONSTRAINT ck_gor_1 CHECK (crm_durumu IN ('acik','atandi','devam_ediyor','sorun_devam_ediyor','onay_bekliyor','duzeltme_bekliyor','tamamlandi','kapatildi','iptal_edildi')),
    CONSTRAINT ck_gor_2 CHECK (oncelik IN ('dusuk','orta','yuksek','kritik')),
    CONSTRAINT ck_gor_3 CHECK (gorev_turu IN ('bakim','ariza','kontrol','montaj','muayene','ziyaret','malzeme','idari','diger')),
    CONSTRAINT ck_gor_4 CHECK (mobil_durumu IN ('TASLAK','CALISILIYOR','GONDERIM_BEKLIYOR','DONDURULDU','DUZELTME_TASLAGI')),
    CONSTRAINT ck_gor_5 CHECK (crm_version >= 0)
);

CREATE TABLE public.gorev_islem_gecmisi (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    kullanici_id BIGINT,
    islem_turu VARCHAR(48) NOT NULL,
    onceki_durum VARCHAR(32),
    yeni_durum VARCHAR(32),
    aciklama TEXT,
    islem_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    crm_islem_referansi BIGINT,
    CONSTRAINT pk_gorev_islem_gecmisi PRIMARY KEY (id)
);

CREATE TABLE public.bakim_formlari (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    crm_bakim_id BIGINT NOT NULL,
    bakim_turu VARCHAR(48),
    baslangic_tarihi TIMESTAMPTZ,
    bitis_tarihi TIMESTAMPTZ,
    gerceklesen_sure_dakika INTEGER,
    yapilan_islemler TEXT,
    tespit_edilen_sorunlar TEXT,
    sonuc TEXT,
    form_durumu VARCHAR(16) DEFAULT 'TASLAK' NOT NULL,
    crm_version BIGINT NOT NULL,
    form_surumu INTEGER NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncellenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_bakim_formlari PRIMARY KEY (id),
    CONSTRAINT uq_bak_1 UNIQUE (organizasyon_id,gorev_id,form_surumu),
    CONSTRAINT ck_bak_1 CHECK (gerceklesen_sure_dakika >= 0),
    CONSTRAINT ck_bak_2 CHECK (crm_version >= 0),
    CONSTRAINT ck_bak_3 CHECK (form_surumu > 0),
    CONSTRAINT ck_bak_4 CHECK (form_durumu IN ('TASLAK','DONDURULDU')),
    CONSTRAINT ck_bak_5 CHECK (bitis_tarihi IS NULL OR (baslangic_tarihi IS NOT NULL AND bitis_tarihi >= baslangic_tarihi))
);

CREATE TABLE public.ariza_mudahale_formlari (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    crm_destek_id BIGINT NOT NULL,
    ariza_tanimi TEXT,
    ariza_nedeni TEXT,
    yapilan_mudahale TEXT,
    cozum_aciklamasi TEXT,
    baslangic_tarihi TIMESTAMPTZ,
    bitis_tarihi TIMESTAMPTZ,
    cozum_durumu VARCHAR(16),
    form_durumu VARCHAR(16) DEFAULT 'TASLAK' NOT NULL,
    crm_version BIGINT NOT NULL,
    form_surumu INTEGER NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncellenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_ariza_mudahale_formlari PRIMARY KEY (id),
    CONSTRAINT uq_arz_1 UNIQUE (organizasyon_id,gorev_id,form_surumu),
    CONSTRAINT ck_arz_1 CHECK (cozum_durumu IN ('COZULDU','COZULEMEDI','PARCA_BEKLIYOR')),
    CONSTRAINT ck_arz_2 CHECK (crm_version >= 0),
    CONSTRAINT ck_arz_3 CHECK (form_surumu > 0),
    CONSTRAINT ck_arz_4 CHECK (form_durumu IN ('TASLAK','DONDURULDU')),
    CONSTRAINT ck_arz_5 CHECK (bitis_tarihi IS NULL OR (baslangic_tarihi IS NOT NULL AND bitis_tarihi >= baslangic_tarihi))
);

CREATE TABLE public.kontrol_listeleri (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    baslik VARCHAR(200) NOT NULL,
    aciklama TEXT,
    liste_turu VARCHAR(24) NOT NULL,
    sablon_surumu INTEGER NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_kontrol_listeleri PRIMARY KEY (id),
    CONSTRAINT uq_kl_1 UNIQUE (organizasyon_id,id),
    CONSTRAINT ck_kl_1 CHECK (sablon_surumu > 0)
);

CREATE TABLE public.kontrol_listesi_maddeleri (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    kontrol_listesi_id BIGINT NOT NULL,
    crm_kontrol_id BIGINT,
    baslik VARCHAR(240) NOT NULL,
    aciklama TEXT,
    zorunlu_mu BOOLEAN DEFAULT false NOT NULL,
    cevap_turu VARCHAR(12) NOT NULL,
    sira_no INTEGER NOT NULL,
    CONSTRAINT pk_kontrol_listesi_maddeleri PRIMARY KEY (id),
    CONSTRAINT uq_km_1 UNIQUE (organizasyon_id,kontrol_listesi_id,sira_no),
    CONSTRAINT uq_km_2 UNIQUE (organizasyon_id,id),
    CONSTRAINT ck_km_1 CHECK (sira_no > 0),
    CONSTRAINT ck_km_2 CHECK (cevap_turu IN ('BOOLEAN','METIN','SAYI'))
);

CREATE TABLE public.kontrol_listesi_cevaplari (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    kontrol_maddesi_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    cevap JSONB NOT NULL,
    aciklama TEXT,
    tamamlanma_tarihi TIMESTAMPTZ NOT NULL,
    guncellenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_kontrol_listesi_cevaplari PRIMARY KEY (id),
    CONSTRAINT uq_kc_1 UNIQUE (organizasyon_id,kontrol_maddesi_id),
    CONSTRAINT ck_kc_1 CHECK (jsonb_typeof(cevap) IN ('boolean','string','number'))
);

CREATE TABLE public.kullanilan_malzemeler (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    malzeme_adi VARCHAR(200) NOT NULL,
    miktar NUMERIC(12,3) NOT NULL,
    birim VARCHAR(24) NOT NULL,
    birim_maliyet NUMERIC(12,2),
    aciklama TEXT,
    kullanim_tarihi TIMESTAMPTZ NOT NULL,
    CONSTRAINT pk_kullanilan_malzemeler PRIMARY KEY (id),
    CONSTRAINT ck_mal_1 CHECK (miktar > 0),
    CONSTRAINT ck_mal_2 CHECK (birim_maliyet >= 0)
);

CREATE TABLE public.saha_notlari (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    not_metni TEXT NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncellenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_saha_notlari PRIMARY KEY (id),
    CONSTRAINT ck_not_1 CHECK (not_metni ~ '[^[:space:]]')
);

CREATE TABLE public.saha_fotograflari (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    fotograf_kategorisi VARCHAR(8) NOT NULL,
    dosya_adi VARCHAR(255) NOT NULL,
    mime_type VARCHAR(16) NOT NULL,
    dosya_boyutu BIGINT NOT NULL,
    depolama_referansi VARCHAR(512) NOT NULL,
    dosya_checksum VARCHAR(64) NOT NULL,
    crm_dosya_id BIGINT,
    aktarim_durumu VARCHAR(32) DEFAULT 'BEKLIYOR' NOT NULL,
    cekilme_tarihi TIMESTAMPTZ,
    yuklenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    crm_dosya_kaynagi VARCHAR(24),
    CONSTRAINT pk_saha_fotograflari PRIMARY KEY (id),
    CONSTRAINT ck_fot_1 CHECK (fotograf_kategorisi IN ('ONCESI','SONRASI','ARIZA','BAKIM','DIGER')),
    CONSTRAINT ck_fot_2 CHECK (mime_type IN ('image/jpeg','image/png')),
    CONSTRAINT ck_fot_3 CHECK (dosya_boyutu BETWEEN 1 AND 5242880),
    CONSTRAINT ck_fot_4 CHECK ((crm_dosya_id IS NULL) = (crm_dosya_kaynagi IS NULL) AND (aktarim_durumu <> 'KABUL' OR crm_dosya_id IS NOT NULL)),
    CONSTRAINT ck_fot_5 CHECK (crm_dosya_kaynagi IN ('gorev_dosyalari','destek_fotograflari')),
    CONSTRAINT ck_fot_6 CHECK (dosya_checksum ~ '^[0-9a-f]{64}$'),
    CONSTRAINT ck_fot_7 CHECK (aktarim_durumu IN ('BEKLIYOR','GONDERILIYOR','KABUL','BASARISIZ','CATISMA','UYARLAMA_BEKLIYOR'))
);

CREATE TABLE public.musteri_imzalari (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    imzalayan_adi VARCHAR(200) NOT NULL,
    imza_depolama_referansi VARCHAR(512) NOT NULL,
    imza_checksum VARCHAR(64) NOT NULL,
    onaylanan_form_surumu INTEGER NOT NULL,
    imza_tarihi TIMESTAMPTZ NOT NULL,
    aktarim_durumu VARCHAR(32) DEFAULT 'BEKLIYOR' NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    bakim_form_surumu INTEGER,
    ariza_form_surumu INTEGER,
    CONSTRAINT pk_musteri_imzalari PRIMARY KEY (id),
    CONSTRAINT ck_imz_1 CHECK (imza_checksum ~ '^[0-9a-f]{64}$'),
    CONSTRAINT ck_imz_2 CHECK (num_nonnulls(bakim_form_surumu, ariza_form_surumu) = 1 AND coalesce(bakim_form_surumu, ariza_form_surumu) = onaylanan_form_surumu),
    CONSTRAINT ck_imz_3 CHECK (aktarim_durumu IN ('BEKLIYOR','GONDERILIYOR','KABUL','BASARISIZ','CATISMA','UYARLAMA_BEKLIYOR'))
);

CREATE TABLE public.onay_islemleri (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT NOT NULL,
    gonderen_kullanici_id BIGINT NOT NULL,
    degerlendiren_kullanici_id BIGINT,
    form_surumu INTEGER NOT NULL,
    onay_durumu VARCHAR(24) DEFAULT 'YEREL_BEKLIYOR' NOT NULL,
    degerlendirme_aciklamasi TEXT,
    crm_onay_referansi BIGINT,
    gonderilme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    degerlendirme_tarihi TIMESTAMPTZ,
    bakim_form_surumu INTEGER,
    ariza_form_surumu INTEGER,
    gonderim_icerigi JSONB NOT NULL,
    CONSTRAINT pk_onay_islemleri PRIMARY KEY (id),
    CONSTRAINT uq_ony_1 UNIQUE (organizasyon_id,gorev_id,form_surumu),
    CONSTRAINT ck_ony_1 CHECK (num_nonnulls(bakim_form_surumu, ariza_form_surumu) <= 1),
    CONSTRAINT ck_ony_2 CHECK (jsonb_typeof(gonderim_icerigi) = 'object'),
    CONSTRAINT ck_ony_3 CHECK (onay_durumu IN ('YEREL_BEKLIYOR','CRM_BEKLIYOR','CRM_ONAY','CRM_IADE','GECERSIZ')),
    CONSTRAINT ck_ony_4 CHECK ((onay_durumu IN ('CRM_ONAY','CRM_IADE')) = (degerlendirme_tarihi IS NOT NULL)),
    CONSTRAINT ck_ony_5 CHECK (form_surumu > 0)
);

CREATE TABLE public.bildirimler (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    gorev_id BIGINT,
    bildirim_turu VARCHAR(24) NOT NULL,
    baslik VARCHAR(160) NOT NULL,
    mesaj TEXT NOT NULL,
    olay_kimligi UUID NOT NULL,
    okundu_mu BOOLEAN DEFAULT false NOT NULL,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    okunma_tarihi TIMESTAMPTZ,
    CONSTRAINT pk_bildirimler PRIMARY KEY (id),
    CONSTRAINT uq_bil_1 UNIQUE (organizasyon_id,kullanici_id,olay_kimligi),
    CONSTRAINT ck_bil_1 CHECK (bildirim_turu IN ('GOREV_ATAMA','GOREV_DEGISIKLIK','BAKIM_HATIRLATMA','ARIZA','ONAY_BEKLIYOR','ONAY_SONUCU','DUZELTME')),
    CONSTRAINT ck_bil_2 CHECK (okundu_mu = (okunma_tarihi IS NOT NULL))
);

CREATE TABLE public.bildirim_tercihleri (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    kullanici_id BIGINT NOT NULL,
    gorev_bildirimleri BOOLEAN DEFAULT false NOT NULL,
    bakim_hatirlatmalari BOOLEAN DEFAULT false NOT NULL,
    ariza_bildirimleri BOOLEAN DEFAULT false NOT NULL,
    onay_bildirimleri BOOLEAN DEFAULT false NOT NULL,
    push_bildirimleri BOOLEAN DEFAULT false NOT NULL,
    guncellenme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_bildirim_tercihleri PRIMARY KEY (id),
    CONSTRAINT uq_bt_1 UNIQUE (organizasyon_id,kullanici_id)
);

CREATE TABLE public.entegrasyon_kuyrugu (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    gorev_id BIGINT,
    kullanici_id BIGINT,
    komut_kimligi UUID NOT NULL,
    korelasyon_kimligi UUID NOT NULL,
    islem_turu VARCHAR(48) NOT NULL,
    hedef_kaynak_turu VARCHAR(12) NOT NULL,
    hedef_crm_id BIGINT,
    beklenen_crm_version BIGINT,
    payload JSONB NOT NULL,
    durum VARCHAR(32) DEFAULT 'BEKLIYOR' NOT NULL,
    deneme_sayisi INTEGER DEFAULT 0 NOT NULL,
    sonraki_deneme_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    son_hata_kodu VARCHAR(64),
    olusturulma_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    tamamlanma_tarihi TIMESTAMPTZ,
    kiralama_kimligi UUID,
    kiralama_bitis_tarihi TIMESTAMPTZ,
    CONSTRAINT pk_entegrasyon_kuyrugu PRIMARY KEY (id),
    CONSTRAINT uq_ek_1 UNIQUE (komut_kimligi),
    CONSTRAINT uq_ek_2 UNIQUE (organizasyon_id,id,korelasyon_kimligi),
    CONSTRAINT ck_ek_1 CHECK (hedef_kaynak_turu IN ('GOREV','BAKIM','DESTEK','DOSYA','IMZA')),
    CONSTRAINT ck_ek_2 CHECK (jsonb_typeof(payload) = 'object'),
    CONSTRAINT ck_ek_3 CHECK (beklenen_crm_version >= 0),
    CONSTRAINT ck_ek_4 CHECK (deneme_sayisi >= 0),
    CONSTRAINT ck_ek_5 CHECK (durum IN ('BEKLIYOR','GONDERILIYOR','TEKRAR_BEKLIYOR','KABUL','BASARISIZ','CATISMA','IPTAL')),
    CONSTRAINT ck_ek_6 CHECK ((durum IN ('KABUL','BASARISIZ','CATISMA','IPTAL')) = (tamamlanma_tarihi IS NOT NULL)),
    CONSTRAINT ck_ek_7 CHECK ((durum = 'GONDERILIYOR' AND num_nonnulls(kiralama_kimligi, kiralama_bitis_tarihi) = 2) OR (durum <> 'GONDERILIYOR' AND num_nonnulls(kiralama_kimligi, kiralama_bitis_tarihi) = 0)),
    CONSTRAINT ck_ek_8 CHECK ((durum IN ('BEKLIYOR','TEKRAR_BEKLIYOR')) = (sonraki_deneme_tarihi IS NOT NULL))
);

CREATE TABLE public.entegrasyon_kayitlari (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    organizasyon_id BIGINT NOT NULL,
    kuyruk_id BIGINT,
    korelasyon_kimligi UUID NOT NULL,
    islem_turu VARCHAR(48) NOT NULL,
    aktarim_yonu VARCHAR(8) NOT NULL,
    sonuc VARCHAR(16) NOT NULL,
    http_durum_kodu INTEGER,
    hata_kodu VARCHAR(64),
    hata_aciklamasi TEXT,
    islem_suresi_ms INTEGER NOT NULL,
    islem_tarihi TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pk_entegrasyon_kayitlari PRIMARY KEY (id),
    CONSTRAINT ck_el_1 CHECK (aktarim_yonu IN ('GELEN','GIDEN')),
    CONSTRAINT ck_el_2 CHECK (sonuc IN ('KABUL','HATA','CATISMA','BELIRSIZ')),
    CONSTRAINT ck_el_3 CHECK (http_durum_kodu BETWEEN 100 AND 599),
    CONSTRAINT ck_el_4 CHECK (islem_suresi_ms >= 0)
);

ALTER TABLE public.kullanicilar ADD CONSTRAINT fk_kul_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kullanici_rolleri ADD CONSTRAINT fk_kr_1 FOREIGN KEY (rol_id) REFERENCES public.roller(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kullanici_rolleri ADD CONSTRAINT fk_kr_2 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kullanici_rolleri ADD CONSTRAINT fk_kr_3 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.mobil_oturumlar ADD CONSTRAINT fk_ot_1 FOREIGN KEY (organizasyon_id,kullanici_id,cihaz_id) REFERENCES public.mobil_cihazlar(organizasyon_id,kullanici_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.mobil_oturumlar ADD CONSTRAINT fk_ot_2 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.mobil_oturumlar ADD CONSTRAINT fk_ot_3 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.mobil_cihazlar ADD CONSTRAINT fk_cih_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.mobil_cihazlar ADD CONSTRAINT fk_cih_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.gorevler ADD CONSTRAINT fk_gor_1 FOREIGN KEY (organizasyon_id,atanan_kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.gorevler ADD CONSTRAINT fk_gor_2 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.gorev_islem_gecmisi ADD CONSTRAINT fk_gis_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.gorev_islem_gecmisi ADD CONSTRAINT fk_gis_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.gorev_islem_gecmisi ADD CONSTRAINT fk_gis_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.bakim_formlari ADD CONSTRAINT fk_bak_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.bakim_formlari ADD CONSTRAINT fk_bak_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.bakim_formlari ADD CONSTRAINT fk_bak_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.ariza_mudahale_formlari ADD CONSTRAINT fk_arz_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.ariza_mudahale_formlari ADD CONSTRAINT fk_arz_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.ariza_mudahale_formlari ADD CONSTRAINT fk_arz_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kontrol_listeleri ADD CONSTRAINT fk_kl_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kontrol_listeleri ADD CONSTRAINT fk_kl_2 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kontrol_listesi_maddeleri ADD CONSTRAINT fk_km_1 FOREIGN KEY (organizasyon_id,kontrol_listesi_id) REFERENCES public.kontrol_listeleri(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kontrol_listesi_maddeleri ADD CONSTRAINT fk_km_2 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kontrol_listesi_cevaplari ADD CONSTRAINT fk_kc_1 FOREIGN KEY (organizasyon_id,kontrol_maddesi_id) REFERENCES public.kontrol_listesi_maddeleri(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kontrol_listesi_cevaplari ADD CONSTRAINT fk_kc_2 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kontrol_listesi_cevaplari ADD CONSTRAINT fk_kc_3 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kullanilan_malzemeler ADD CONSTRAINT fk_mal_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kullanilan_malzemeler ADD CONSTRAINT fk_mal_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.kullanilan_malzemeler ADD CONSTRAINT fk_mal_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.saha_notlari ADD CONSTRAINT fk_not_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.saha_notlari ADD CONSTRAINT fk_not_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.saha_notlari ADD CONSTRAINT fk_not_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.saha_fotograflari ADD CONSTRAINT fk_fot_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.saha_fotograflari ADD CONSTRAINT fk_fot_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.saha_fotograflari ADD CONSTRAINT fk_fot_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.musteri_imzalari ADD CONSTRAINT fk_imz_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.musteri_imzalari ADD CONSTRAINT fk_imz_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.musteri_imzalari ADD CONSTRAINT fk_imz_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.musteri_imzalari ADD CONSTRAINT fk_imz_4 FOREIGN KEY (organizasyon_id,gorev_id,bakim_form_surumu) REFERENCES public.bakim_formlari(organizasyon_id,gorev_id,form_surumu) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.musteri_imzalari ADD CONSTRAINT fk_imz_5 FOREIGN KEY (organizasyon_id,gorev_id,ariza_form_surumu) REFERENCES public.ariza_mudahale_formlari(organizasyon_id,gorev_id,form_surumu) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.onay_islemleri ADD CONSTRAINT fk_ony_1 FOREIGN KEY (organizasyon_id,gonderen_kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.onay_islemleri ADD CONSTRAINT fk_ony_2 FOREIGN KEY (organizasyon_id,degerlendiren_kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.onay_islemleri ADD CONSTRAINT fk_ony_3 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.onay_islemleri ADD CONSTRAINT fk_ony_4 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.onay_islemleri ADD CONSTRAINT fk_ony_5 FOREIGN KEY (organizasyon_id,gorev_id,bakim_form_surumu) REFERENCES public.bakim_formlari(organizasyon_id,gorev_id,form_surumu) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.onay_islemleri ADD CONSTRAINT fk_ony_6 FOREIGN KEY (organizasyon_id,gorev_id,ariza_form_surumu) REFERENCES public.ariza_mudahale_formlari(organizasyon_id,gorev_id,form_surumu) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.bildirimler ADD CONSTRAINT fk_bil_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.bildirimler ADD CONSTRAINT fk_bil_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.bildirimler ADD CONSTRAINT fk_bil_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.bildirim_tercihleri ADD CONSTRAINT fk_bt_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.bildirim_tercihleri ADD CONSTRAINT fk_bt_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.entegrasyon_kuyrugu ADD CONSTRAINT fk_ek_1 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.entegrasyon_kuyrugu ADD CONSTRAINT fk_ek_2 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES public.kullanicilar(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.entegrasyon_kuyrugu ADD CONSTRAINT fk_ek_3 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES public.gorevler(organizasyon_id,id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.entegrasyon_kayitlari ADD CONSTRAINT fk_el_1 FOREIGN KEY (organizasyon_id,kuyruk_id,korelasyon_kimligi) REFERENCES public.entegrasyon_kuyrugu(organizasyon_id,id,korelasyon_kimligi) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;
ALTER TABLE public.entegrasyon_kayitlari ADD CONSTRAINT fk_el_2 FOREIGN KEY (organizasyon_id) REFERENCES public.organizasyonlar(id) MATCH SIMPLE ON DELETE RESTRICT ON UPDATE RESTRICT;

CREATE INDEX ix_kul_1 ON public.kullanicilar (organizasyon_id,aktif_mi,soyad,ad);
CREATE INDEX ix_ot_1 ON public.mobil_oturumlar (organizasyon_id,kullanici_id,cihaz_id) WHERE iptal_tarihi IS NULL;
CREATE INDEX ix_ot_2 ON public.mobil_oturumlar (sona_erme_tarihi) WHERE iptal_tarihi IS NULL;
CREATE INDEX ix_gor_1 ON public.gorevler (organizasyon_id,atanan_kullanici_id,son_tarih);
CREATE INDEX ix_gor_2 ON public.gorevler (organizasyon_id,crm_durumu,son_tarih);
CREATE INDEX ix_gor_3 ON public.gorevler (organizasyon_id,oncelik,son_tarih);
CREATE INDEX ix_gor_4 ON public.gorevler (organizasyon_id,son_tarih);
CREATE INDEX ix_gor_5 ON public.gorevler (organizasyon_id,crm_bakim_id) WHERE crm_bakim_id IS NOT NULL;
CREATE INDEX ix_gor_6 ON public.gorevler (organizasyon_id,crm_destek_id) WHERE crm_destek_id IS NOT NULL;
CREATE INDEX ix_gis_1 ON public.gorev_islem_gecmisi (organizasyon_id,gorev_id,islem_tarihi);
CREATE INDEX ix_kl_1 ON public.kontrol_listeleri (organizasyon_id,gorev_id);
CREATE INDEX ix_mal_1 ON public.kullanilan_malzemeler (organizasyon_id,gorev_id);
CREATE INDEX ix_not_1 ON public.saha_notlari (organizasyon_id,gorev_id,olusturulma_tarihi);
CREATE INDEX ix_fot_1 ON public.saha_fotograflari (organizasyon_id,gorev_id);
CREATE INDEX ix_imz_1 ON public.musteri_imzalari (organizasyon_id,gorev_id,onaylanan_form_surumu);
CREATE INDEX ix_ony_1 ON public.onay_islemleri (organizasyon_id,onay_durumu,gonderilme_tarihi);
CREATE INDEX ix_bil_1 ON public.bildirimler (organizasyon_id,kullanici_id,olusturulma_tarihi);
CREATE INDEX ix_bil_2 ON public.bildirimler (organizasyon_id,kullanici_id) WHERE okundu_mu = false;
CREATE INDEX ix_ek_1 ON public.entegrasyon_kuyrugu (sonraki_deneme_tarihi,id) WHERE durum IN ('BEKLIYOR','TEKRAR_BEKLIYOR');
CREATE INDEX ix_ek_2 ON public.entegrasyon_kuyrugu (kiralama_bitis_tarihi,id) WHERE durum = 'GONDERILIYOR';
CREATE INDEX ix_ek_3 ON public.entegrasyon_kuyrugu (organizasyon_id,gorev_id,olusturulma_tarihi);
CREATE INDEX ix_el_1 ON public.entegrasyon_kayitlari (organizasyon_id,kuyruk_id,islem_tarihi);
CREATE INDEX ix_el_2 ON public.entegrasyon_kayitlari (organizasyon_id,korelasyon_kimligi,islem_tarihi);
