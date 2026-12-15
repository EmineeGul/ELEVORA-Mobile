CREATE TABLE malzeme_katalogu (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 organizasyon_id bigint NOT NULL REFERENCES organizasyonlar(id),
 kod varchar(64) NOT NULL, ad varchar(200) NOT NULL, kategori text NOT NULL,
 birim varchar(24) NOT NULL, bolunebilir boolean NOT NULL, seri_takibi boolean NOT NULL,
 marka text, model text, aktif boolean NOT NULL DEFAULT true,
 UNIQUE(organizasyon_id,kod), UNIQUE(organizasyon_id,id),
 CHECK (NOT seri_takibi OR NOT bolunebilir),
 CHECK (lower(birim)<>'adet' OR NOT bolunebilir)
);

CREATE TABLE gorev_malzeme_durumu (
 organizasyon_id bigint NOT NULL, gorev_id bigint PRIMARY KEY, kullanildi boolean,
 surum bigint NOT NULL DEFAULT 0, kayit_zamani timestamptz,
 FOREIGN KEY(organizasyon_id,gorev_id) REFERENCES gorevler(organizasyon_id,id)
);

ALTER TABLE kullanilan_malzemeler
 ADD COLUMN katalog_id bigint,
 ADD COLUMN madde_id bigint,
 ADD COLUMN silinme timestamptz,
 ADD UNIQUE(organizasyon_id,gorev_id,id),
 ADD UNIQUE(organizasyon_id,gorev_id,id,katalog_id),
 ADD FOREIGN KEY(organizasyon_id,katalog_id) REFERENCES malzeme_katalogu(organizasyon_id,id),
 ADD FOREIGN KEY(organizasyon_id,madde_id) REFERENCES kontrol_listesi_maddeleri(organizasyon_id,id);

CREATE TABLE parca_degisimleri (
 organizasyon_id bigint NOT NULL, gorev_id bigint NOT NULL, kullanim_id bigint PRIMARY KEY,
 katalog_id bigint NOT NULL, ayrinti jsonb NOT NULL, silinme timestamptz,
 UNIQUE(organizasyon_id,gorev_id,kullanim_id),
 FOREIGN KEY(organizasyon_id,gorev_id,kullanim_id,katalog_id)
 REFERENCES kullanilan_malzemeler(organizasyon_id,gorev_id,id,katalog_id),
 CHECK (coalesce(btrim(ayrinti->>'reason'),'')<>'')
);

CREATE TABLE parca_serileri (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 organizasyon_id bigint NOT NULL,gorev_id bigint NOT NULL,kullanim_id bigint NOT NULL,
 katalog_id bigint NOT NULL, seri text NOT NULL CHECK (btrim(seri)<>''),
 takilma timestamptz NOT NULL DEFAULT now(), sokulme timestamptz, sokum_gorevi bigint,
 FOREIGN KEY(organizasyon_id,gorev_id,kullanim_id,katalog_id)
 REFERENCES kullanilan_malzemeler(organizasyon_id,gorev_id,id,katalog_id),
 FOREIGN KEY(organizasyon_id,sokum_gorevi) REFERENCES gorevler(organizasyon_id,id)
);
CREATE UNIQUE INDEX aktif_seri ON parca_serileri(organizasyon_id,katalog_id,upper(btrim(seri))) WHERE sokulme IS NULL;

ALTER TABLE saha_fotograflari ADD UNIQUE(organizasyon_id,gorev_id,dosya_id);
CREATE TABLE parca_fotograflari (
 organizasyon_id bigint NOT NULL,gorev_id bigint NOT NULL,kullanim_id bigint NOT NULL,
 dosya_id uuid NOT NULL, taraf text NOT NULL CHECK(taraf IN ('OLD','NEW')),
 PRIMARY KEY(kullanim_id,taraf),
 FOREIGN KEY(organizasyon_id,gorev_id,kullanim_id) REFERENCES parca_degisimleri(organizasyon_id,gorev_id,kullanim_id),
 FOREIGN KEY(organizasyon_id,gorev_id,dosya_id) REFERENCES saha_fotograflari(organizasyon_id,gorev_id,dosya_id)
);

CREATE TABLE malzeme_ihtiyaclari (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, organizasyon_id bigint NOT NULL,
 gorev_id bigint NOT NULL, katalog_id bigint NOT NULL,
 miktar numeric(12,3) NOT NULL CHECK(miktar>0), neden text NOT NULL CHECK(btrim(neden)<>''),
 oncelik text NOT NULL CHECK(oncelik IN ('Normal','Yüksek','Acil')), aciklama text,
 tarih timestamptz NOT NULL DEFAULT now(), silinme timestamptz,
 FOREIGN KEY(organizasyon_id,gorev_id) REFERENCES gorevler(organizasyon_id,id),
 FOREIGN KEY(organizasyon_id,katalog_id) REFERENCES malzeme_katalogu(organizasyon_id,id)
);

CREATE TABLE malzeme_gecmisi (
 organizasyon_id bigint NOT NULL,gorev_id bigint NOT NULL,kullanici_id bigint NOT NULL,
 istek_id uuid NOT NULL, istek jsonb NOT NULL, kayit_id bigint, tarih timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(gorev_id,istek_id),
 FOREIGN KEY(organizasyon_id,gorev_id) REFERENCES gorevler(organizasyon_id,id),
 FOREIGN KEY(organizasyon_id,kullanici_id) REFERENCES kullanicilar(organizasyon_id,id)
);

CREATE FUNCTION miktar_dogrula() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE c malzeme_katalogu%ROWTYPE;
BEGIN
 IF NEW.katalog_id IS NOT NULL THEN
  SELECT * INTO STRICT c FROM malzeme_katalogu WHERE organizasyon_id=NEW.organizasyon_id AND id=NEW.katalog_id;
  IF NEW.miktar='NaN'::numeric OR (NOT c.bolunebilir AND NEW.miktar<>trunc(NEW.miktar)) THEN
   RAISE EXCEPTION 'invalid quantity' USING ERRCODE='23514';
  END IF;
  IF TG_TABLE_NAME='kullanilan_malzemeler' THEN
   IF NEW.birim<>c.birim THEN RAISE EXCEPTION 'invalid unit' USING ERRCODE='23514'; END IF;
  END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER kullanim_miktar BEFORE INSERT OR UPDATE ON kullanilan_malzemeler FOR EACH ROW EXECUTE FUNCTION miktar_dogrula();
CREATE TRIGGER ihtiyac_miktar BEFORE INSERT OR UPDATE ON malzeme_ihtiyaclari FOR EACH ROW EXECUTE FUNCTION miktar_dogrula();
