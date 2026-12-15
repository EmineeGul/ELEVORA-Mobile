ALTER TABLE saha_fotograflari DROP CONSTRAINT ck_fot_1, DROP CONSTRAINT ck_fot_3;
ALTER TABLE saha_fotograflari ALTER COLUMN fotograf_kategorisi TYPE varchar(32),
 ADD CONSTRAINT ck_fot_1 CHECK (fotograf_kategorisi IN ('ONCESI','SONRASI','ARIZA','BAKIM','DIGER','UYGUNSUZLUK','GENEL','MUDAHALE_ONCESI','TESPIT','MUDAHALE','PARCA','MUDAHALE_SONRASI')),
 ADD CONSTRAINT ck_fot_3 CHECK (dosya_boyutu BETWEEN 1 AND 10485760);

CREATE TABLE saha_belgeleri (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 organizasyon_id bigint NOT NULL, gorev_id bigint NOT NULL, kullanici_id bigint NOT NULL,
 kategori varchar(32) NOT NULL CHECK (kategori IN ('TEKNIK','TEST','SERVIS','BAKIM_BELGESI','PARCA_BELGESI','DIGER')),
 dosya_adi varchar(255) NOT NULL, mime_type varchar(16) NOT NULL CHECK (mime_type='application/pdf'),
 dosya_boyutu bigint NOT NULL CHECK (dosya_boyutu BETWEEN 1 AND 10485760),
 depolama_referansi varchar(512) NOT NULL UNIQUE,
 dosya_checksum varchar(64) NOT NULL CHECK (dosya_checksum ~ '^[0-9a-f]{64}$'),
 yuklenme_tarihi timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (organizasyon_id,gorev_id) REFERENCES gorevler(organizasyon_id,id),
 FOREIGN KEY (organizasyon_id,kullanici_id) REFERENCES kullanicilar(organizasyon_id,id)
);
ALTER TABLE kontrol_listesi_maddeleri ADD COLUMN kanit_zorunlu boolean NOT NULL DEFAULT false;
ALTER TABLE saha_fotograflari
 ADD COLUMN dosya_id uuid NOT NULL DEFAULT gen_random_uuid() UNIQUE,
 ADD COLUMN istek_id uuid,
 ADD COLUMN aciklama text,
 ADD COLUMN madde_id bigint,
 ADD COLUMN guncelleme timestamptz NOT NULL DEFAULT now(),
 ADD COLUMN silinme timestamptz,
 ADD COLUMN temizleme timestamptz,
 ADD FOREIGN KEY (organizasyon_id,madde_id) REFERENCES kontrol_listesi_maddeleri(organizasyon_id,id),
 ADD UNIQUE (organizasyon_id,gorev_id,istek_id);
CREATE INDEX saha_fotograflari_retention ON saha_fotograflari(silinme) WHERE temizleme IS NULL AND silinme IS NOT NULL;
ALTER TABLE saha_belgeleri
 ADD COLUMN dosya_id uuid NOT NULL DEFAULT gen_random_uuid() UNIQUE,
 ADD COLUMN istek_id uuid,
 ADD COLUMN aciklama text,
 ADD COLUMN madde_id bigint,
 ADD COLUMN guncelleme timestamptz NOT NULL DEFAULT now(),
 ADD COLUMN silinme timestamptz,
 ADD COLUMN temizleme timestamptz,
 ADD FOREIGN KEY (organizasyon_id,madde_id) REFERENCES kontrol_listesi_maddeleri(organizasyon_id,id),
 ADD UNIQUE (organizasyon_id,gorev_id,istek_id);
CREATE INDEX saha_belgeleri_retention ON saha_belgeleri(silinme) WHERE temizleme IS NULL AND silinme IS NOT NULL;
CREATE VIEW gorev_dosyalari AS
 SELECT organizasyon_id,gorev_id,kullanici_id,dosya_id,istek_id,aciklama,madde_id,
 fotograf_kategorisi AS kategori,dosya_adi,mime_type,dosya_boyutu,depolama_referansi,
 dosya_checksum,yuklenme_tarihi,silinme,temizleme FROM saha_fotograflari
 UNION ALL
 SELECT organizasyon_id,gorev_id,kullanici_id,dosya_id,istek_id,aciklama,madde_id,
 kategori,dosya_adi,mime_type,dosya_boyutu,depolama_referansi,
 dosya_checksum,yuklenme_tarihi,silinme,temizleme FROM saha_belgeleri;
