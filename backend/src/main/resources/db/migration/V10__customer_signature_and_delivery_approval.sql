ALTER TABLE servis_raporlari ADD UNIQUE (organizasyon_id,gorev_id,id);
ALTER TABLE musteri_imzalari
 ALTER COLUMN imzalayan_adi DROP NOT NULL,
 ALTER COLUMN imza_depolama_referansi DROP NOT NULL,
 ALTER COLUMN imza_checksum DROP NOT NULL,
 ALTER COLUMN imza_tarihi DROP NOT NULL,
 ADD COLUMN durum text NOT NULL DEFAULT 'LEGACY',
 ADD COLUMN rapor_id bigint,
 ADD COLUMN rapor_surumu bigint,
 ADD COLUMN rapor_ozeti varchar(64),
 ADD COLUMN rapor_kopyasi jsonb,
 ADD COLUMN kayit_surumu bigint,
 ADD COLUMN bilgiler jsonb,
 ADD COLUMN beyan text,
 ADD COLUMN beyan_surumu text,
 ADD COLUMN girisim_zamani timestamptz,
 ADD COLUMN teslim_zamani timestamptz,
 ADD COLUMN gecersiz_nedeni text,
 ADD COLUMN gecersiz_zamani timestamptz,
 ADD FOREIGN KEY (organizasyon_id,gorev_id,rapor_id)
 REFERENCES servis_raporlari(organizasyon_id,gorev_id,id),
 ADD UNIQUE(organizasyon_id,gorev_id,kayit_surumu),
 ADD CHECK ((gecersiz_nedeni IS NULL)=(gecersiz_zamani IS NULL)),
 ADD CHECK (durum='LEGACY' OR (rapor_id IS NOT NULL AND rapor_surumu IS NOT NULL AND rapor_surumu>0
    AND rapor_ozeti IS NOT NULL AND rapor_ozeti ~ '^[a-f0-9]{64}$'
    AND kayit_surumu IS NOT NULL AND kayit_surumu>0 AND bilgiler IS NOT NULL AND jsonb_typeof(bilgiler)='object')),
 ADD CHECK (CASE WHEN durum='LEGACY' THEN num_nonnulls(imza_tarihi,imza_checksum,imza_depolama_referansi,imzalayan_adi)=4
 WHEN durum='SIGNED' THEN num_nonnulls(imza_tarihi,imza_checksum,imza_depolama_referansi,imzalayan_adi,
   beyan,beyan_surumu,teslim_zamani,girisim_zamani,rapor_kopyasi)=9 AND btrim(imzalayan_adi)<>''
   AND btrim(coalesce(bilgiler->>'authority',''))<>''
   AND bilgiler @> '{"unsigned":false}'::jsonb
   AND btrim(beyan)<>'' AND btrim(beyan_surumu)<>''
   AND jsonb_typeof(rapor_kopyasi)='object'
   AND imza_depolama_referansi ~ '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$'
 ELSE num_nonnulls(imza_tarihi,imza_checksum,imza_depolama_referansi,beyan,beyan_surumu,teslim_zamani)=0
   AND ((durum='DRAFT' AND girisim_zamani IS NULL) OR (durum='UNSIGNED' AND girisim_zamani IS NOT NULL
   AND rapor_kopyasi IS NOT NULL AND jsonb_typeof(rapor_kopyasi)='object'
   AND bilgiler @> '{"unsigned":true}'::jsonb AND btrim(coalesce(bilgiler->>'reason',''))<>''
   AND btrim(coalesce(bilgiler->>'explanation',''))<>'')) END);
ALTER TABLE musteri_imzalari ALTER COLUMN durum DROP DEFAULT;
CREATE UNIQUE INDEX ux_imza_aktif ON musteri_imzalari(organizasyon_id,gorev_id)
 WHERE gecersiz_zamani IS NULL AND durum<>'LEGACY';
CREATE UNIQUE INDEX ux_imza_dosya ON musteri_imzalari(imza_depolama_referansi) WHERE durum='SIGNED';
CREATE UNIQUE INDEX ux_imza_tekrar ON musteri_imzalari(organizasyon_id,imza_checksum) WHERE durum='SIGNED';
CREATE INDEX ix_imza_rapor ON musteri_imzalari(organizasyon_id,gorev_id,rapor_id,rapor_surumu);
CREATE FUNCTION invalidate_delivery_on_report_change() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.rapor_surumu<>OLD.rapor_surumu OR NEW.icerik_ozeti<>OLD.icerik_ozeti THEN
  UPDATE musteri_imzalari SET gecersiz_nedeni='REPORT_CHANGED',gecersiz_zamani=clock_timestamp()
   WHERE organizasyon_id=NEW.organizasyon_id AND gorev_id=NEW.gorev_id AND rapor_id=NEW.id AND gecersiz_zamani IS NULL;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER delivery_report_change AFTER UPDATE ON servis_raporlari
 FOR EACH ROW EXECUTE FUNCTION invalidate_delivery_on_report_change();
