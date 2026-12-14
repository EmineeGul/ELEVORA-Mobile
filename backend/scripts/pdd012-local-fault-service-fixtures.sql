\set ON_ERROR_STOP on

BEGIN;
DO $fixture$
DECLARE
    technician BIGINT;
    organization BIGINT;
    task_key BIGINT;
    checklist BIGINT;
    fixture RECORD;
BEGIN
    IF current_database() <> 'elevora_mobile_db'
       OR host(inet_server_addr()) NOT IN ('127.0.0.1', '::1') THEN
        RAISE EXCEPTION 'Bu örnek veriler yalnızca yerel mobil geliştirme veritabanı içindir.';
    END IF;

    PERFORM pg_advisory_xact_lock(120012);
    SELECT u.id, u.organizasyon_id INTO STRICT technician, organization
      FROM kullanicilar u
      JOIN organizasyonlar o ON o.id = u.organizasyon_id
      JOIN kullanici_rolleri ur ON ur.organizasyon_id = u.organizasyon_id AND ur.kullanici_id = u.id
      JOIN roller r ON r.id = ur.rol_id
     WHERE u.aktif_mi AND u.mobil_erisim_aktif_mi AND u.parola_hash IS NOT NULL
       AND o.aktif_mi AND r.rol_kodu = 'FIELD_PERSONNEL'
       AND u.crm_kullanici_id IS NULL AND o.crm_organizasyon_id IS NULL;

    FOR fixture IN SELECT * FROM (VALUES
        ('PDD-012-TEST', 'ariza', 'Arıza ekranı doğrulama görevi', 'Kapının düzensiz çalıştığı bildirildi.'),
        ('PDD-012-SERVICE-TEST', 'kontrol', 'Servis kontrolü doğrulama görevi', 'Servis kontrolü talep edildi.')
    ) AS data(number, type, title, description)
    LOOP
        SELECT id INTO task_key FROM gorevler
        WHERE organizasyon_id = organization AND atanan_kullanici_id = technician
            AND crm_gorev_id IS NULL AND gorev_no = fixture.number AND gorev_turu = fixture.type;

        IF task_key IS NULL THEN
            IF EXISTS (SELECT 1 FROM gorevler WHERE organizasyon_id = organization AND gorev_no = fixture.number) THEN
                RAISE EXCEPTION 'Örnek görev kodu başka bir kayıt tarafından kullanılıyor: %', fixture.number;
            END IF;
            INSERT INTO gorevler (organizasyon_id, atanan_kullanici_id, gorev_no, baslik, aciklama,
                gorev_turu, oncelik, crm_durumu, crm_version, planlanan_baslangic, son_senkronizasyon_tarihi)
            VALUES (organization, technician, fixture.number, fixture.title, fixture.description,
                fixture.type, 'orta', 'atandi', 0, now(), now())
            RETURNING id INTO task_key;
        END IF;

        IF NOT EXISTS (SELECT 1 FROM kontrol_listeleri WHERE organizasyon_id = organization AND gorev_id = task_key) THEN
            INSERT INTO kontrol_listeleri (organizasyon_id, gorev_id, baslik, liste_turu, sablon_surumu)
            VALUES (organization, task_key, 'Örnek son kontroller', 'SERVIS', 1)
            RETURNING id INTO checklist;

            INSERT INTO kontrol_listesi_maddeleri (organizasyon_id, kontrol_listesi_id, baslik, aciklama,
                zorunlu_mu, cevap_turu, sira_no, uygulanamaz_izinli, guvenlik_kontrolu)
            VALUES (organization, checklist, 'Örnek güvenlik kontrolü', 'Yerel test verisi', true, 'METIN', 1, false, true),
                (organization, checklist, 'Örnek servis kontrolü', 'Yerel test verisi', true, 'METIN', 2, true, false);
        END IF;
        RAISE NOTICE 'Örnek görev: %, yerel kimlik: %', fixture.number, task_key;
    END LOOP;
EXCEPTION WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
    RAISE EXCEPTION 'Örnek görevler için tam olarak bir aktif yerel saha personeli hesabı gerekir.';
END;
$fixture$;
COMMIT;
