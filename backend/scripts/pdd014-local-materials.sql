\set ON_ERROR_STOP on
BEGIN;
DO $$
BEGIN
 IF current_database()<>'elevora_mobile_db' OR coalesce(host(inet_server_addr()),'') NOT IN ('127.0.0.1','::1') THEN
  RAISE EXCEPTION 'Local mobile only';
 END IF;
 INSERT INTO malzeme_katalogu(organizasyon_id,kod,ad,kategori,birim,bolunebilir,seri_takibi)
 SELECT DISTINCT g.organizasyon_id,v.* FROM gorevler g CROSS JOIN (VALUES
 ('MLZ-0018','Kapı Fotosel Sensörü','Kapı Sistemleri','Adet',false,true),
 ('MLZ-0024','Bağlantı Konnektörü','Elektrik ve Elektronik','Adet',false,false),
 ('MLZ-0031','Kapı Kontak Anahtarı','Kapı Sistemleri','Adet',false,false),
 ('MLZ-0042','Asansör Rölesi','Elektrik ve Elektronik','Adet',false,true),
 ('MLZ-0056','Yağlama Malzemesi','Sarf Malzemeleri','Litre',true,false),
 ('MLZ-0063','Bağlantı Kablosu','Elektrik ve Elektronik','Metre',true,false)) v
 WHERE g.gorev_no='PDD-011-TEST' AND g.crm_gorev_id=-110011
 ON CONFLICT(organizasyon_id,kod) DO NOTHING;
END $$;
COMMIT;
