\set ON_ERROR_STOP on

BEGIN;
DO $fixture$
DECLARE
    technician_id BIGINT;
    organization_id BIGINT;
    task_id BIGINT;
    checklist_id BIGINT;
BEGIN
    IF current_database() <> 'elevora_mobile_db'
       OR coalesce(inet_server_addr()::text, '') NOT IN ('127.0.0.1/32', '::1/128', '127.0.0.1', '::1') THEN
        RAISE EXCEPTION 'Bu örnek veri yalnızca yerel mobil geliştirme veritabanı içindir.';
    END IF;

    PERFORM pg_advisory_xact_lock(110011);
    SELECT u.id, u.organizasyon_id INTO STRICT technician_id, organization_id
      FROM kullanicilar u
      JOIN organizasyonlar o ON o.id = u.organizasyon_id
      JOIN kullanici_rolleri ur ON ur.organizasyon_id = u.organizasyon_id AND ur.kullanici_id = u.id
      JOIN roller r ON r.id = ur.rol_id
     WHERE u.aktif_mi AND u.mobil_erisim_aktif_mi AND u.parola_hash IS NOT NULL
       AND o.aktif_mi AND r.rol_kodu = 'FIELD_PERSONNEL'
       AND u.crm_kullanici_id IS NULL AND o.crm_organizasyon_id IS NULL;

    SELECT id INTO task_id FROM gorevler
     WHERE organizasyon_id = organization_id AND atanan_kullanici_id = technician_id
       AND crm_gorev_id = -110011 AND gorev_no = 'PDD-011-TEST' AND gorev_turu = 'bakim';

    IF task_id IS NULL THEN
        INSERT INTO gorevler (organizasyon_id, atanan_kullanici_id, crm_gorev_id, gorev_no, baslik,
            aciklama, crm_durumu, oncelik, gorev_turu, planlanan_baslangic, crm_version, son_senkronizasyon_tarihi)
        VALUES (organization_id, technician_id, -110011, 'PDD-011-TEST', 'Bakım ekranı doğrulama görevi',
            'Yerel geliştirme örneği. Maddeler teknik bakım prosedürü olarak kullanılmaz.',
            'atandi', 'orta', 'bakim', now(), 0, now())
        RETURNING id INTO task_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM kontrol_listeleri
        WHERE organizasyon_id = organization_id AND gorev_id = task_id) THEN
        INSERT INTO kontrol_listeleri (organizasyon_id, gorev_id, baslik, liste_turu, sablon_surumu)
        VALUES (organization_id, task_id, 'Mekanik kontroller', 'BAKIM', 1)
        RETURNING id INTO checklist_id;

        INSERT INTO kontrol_listesi_maddeleri (organizasyon_id, kontrol_listesi_id, baslik,
            zorunlu_mu, cevap_turu, sira_no, uygulanamaz_izinli)
        VALUES (organization_id, checklist_id, 'Kabin ve kat kapılarının kontrolü', true, 'METIN', 1, false),
               (organization_id, checklist_id, 'Ray ve kılavuz sistemlerinin kontrolü', true, 'METIN', 2, true);

        INSERT INTO kontrol_listeleri (organizasyon_id, gorev_id, baslik, liste_turu, sablon_surumu)
        VALUES (organization_id, task_id, 'Elektriksel kontroller', 'BAKIM', 1)
        RETURNING id INTO checklist_id;

        INSERT INTO kontrol_listesi_maddeleri (organizasyon_id, kontrol_listesi_id, baslik,
            zorunlu_mu, cevap_turu, sira_no, uygulanamaz_izinli)
        VALUES (organization_id, checklist_id, 'Kontrol panosunun kontrolü', true, 'METIN', 1, false);
    END IF;

    RAISE NOTICE 'PDD-011-TEST görev kimliği %', task_id;
EXCEPTION
    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        RAISE EXCEPTION 'Örnek görev için tam olarak bir aktif yerel saha personeli hesabı gerekir.';
END;
$fixture$;
COMMIT;
