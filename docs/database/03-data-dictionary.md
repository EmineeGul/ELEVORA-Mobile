# Veri sözlüğü

## PDD-020 türetilen alanlar

Yeni fiziksel sütun eklenmedi. category kişisel görünüm grubudur. activity doğrulanmış son işlem zamanıdır. submission gönderim kaydının id değeridir. sequence gönderim form_surumu değeridir. version rapor sürümüdür. signature güncel teslim durumunu, submittedSignature gönderim anındaki durumu gösterir. fresh okunmamış karar bildiriminden türetilir. Liste revision alanı sayfalama sırasında sonuç kümesinin değişimini algılar. [Kaynaklar](../modules/task-approval-history/06-database-mapping.md)

## V10 musteri_imzalari ek alanları

durum zorunludur. Diğer yeni sütunların zorunluluğu [kayıt türüne](../modules/customer-signature-delivery/06-database-mapping.md) bağlıdır. Önceki kayıtlar LEGACY olarak korunur.

| Sütun | Tip | Anlam |
| --- | --- | --- |
| durum | text | LEGACY, DRAFT, SIGNED veya UNSIGNED |
| rapor_id | bigint | Organizasyon ve görevle bileşik rapor FK |
| rapor_surumu | bigint | Kayda bağlanan rapor sürümü |
| rapor_ozeti | varchar(64) | Rapor içeriğinin SHA-256 özeti |
| rapor_kopyasi | jsonb | İmza veya girişim anındaki rapor |
| kayit_surumu | bigint | Görev içinde tekil teslim sürümü |
| bilgiler | jsonb | Kişi, yetki, telefon, görüş veya gerekçe ve kanıt |
| beyan | text | İmzalanan beyan |
| beyan_surumu | text | Beyan metninin sürümü |
| girisim_zamani | timestamptz | Teslim girişimi |
| teslim_zamani | timestamptz | Başarılı teslim |
| gecersiz_nedeni | text | REPLACED veya REPORT_CHANGED |
| gecersiz_zamani | timestamptz | Geçersizleştirme anı |

## V9 servis_raporlari

| Sütun | Tip | Anlam |
|---|---|---|
| id | bigint identity | Birincil anahtar |
| organizasyon_id, gorev_id | bigint | Bileşik görev ilişkisi ve benzersiz güncel rapor |
| rapor_no | text unique | İstanbul yılı ve servis_rapor_no_seq |
| hazirlayan_kullanici_id | bigint | Son kaydı yapan organizasyon kullanıcısı |
| rapor_aciklamasi, musteri_onerileri | varchar(2000) | Özgün metin |
| oneri_turleri | jsonb | Öneri dizisi |
| rapor_surumu, kilit_surumu | bigint | Pozitif içerik ve yazma sürümleri |
| icerik_ozeti | varchar(64) | Son kayıt SHA-256 |
| beyan_kullanici_id, beyan_tarihi, beyan_icerik_ozeti | bigint, timestamptz, varchar(64) | Birlikte boş veya birlikte dolu. Doluysa özet kayıtla aynı |
| olusturulma_tarihi, guncellenme_tarihi | timestamptz | Oluşturma ve son kayıt |

## PDD-017 · V8

| Alan | Anlamı |
|---|---|
| gorevler.birikmis_sure_ms | BIGINT, negatif olamaz. Kapalı çalışma aralıklarının toplamı. Eski kayıtlarda boş olabilir. |
| gorevler.aktif_baslangic | TIMESTAMPTZ, açık çalışma aralığının başlangıcı. Duraklatma ve gönderimde temizlenir. |
| onay_islemleri.onay_durumu | YEREL_ONAY ve YEREL_IADE sonuçlarında degerlendirme_tarihi zorunludur. CRM değerleri korunur. |

`—` tanım bulunmadığını gösterir. Nullable alan verilmezse varsayılanı yokken NULL oluşur. Bileşik kısıtlamalar aynı kimlikle birden çok satırda görünür. UUID’leri ve güncelleme zamanlarını backend yazar. Zamanlar şirket bölgesinde görüntülenir. CRM kimliklerinin kapsamı [CRM veri eşlemesinde](07-crm-data-mapping.md) açıklanır.

## organizasyonlar

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `crm_organizasyon_id` | `BIGINT` | 64 bit | Evet | — | — | — | uq_org_1 | — | CRM şirket kimliği, yerel kuruluşta boş |
| `firma_adi` | `VARCHAR(240)` | 240 karakter | Hayır | — | — | — | — | — | CRM firma unvanı |
| `aktif_mi` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | CRM şirket erişiminin etkinliği |
| `zaman_dilimi` | `VARCHAR(64)` | 64 karakter | Hayır | — | — | — | — | — | IANA bölge adı, backend doğrular |
| `son_senkronizasyon_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | Son başarılı CRM eşitlemesi |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Kayıt oluşturma anı |
| `guncellenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Son yerel değişiklik anı |

## kullanicilar

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | uq_kul_2 | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_kul_1 | uq_kul_1, uq_kul_2 | — | Yerel şirket kimliği |
| `crm_kullanici_id` | `BIGINT` | 64 bit | Evet | — | — | — | uq_kul_1 | — | CRM kullanıcı kimliği, yerel hesapta boş |
| `ad` | `VARCHAR(100)` | 100 karakter | Hayır | — | — | — | — | — | Kullanıcının adı |
| `soyad` | `VARCHAR(100)` | 100 karakter | Hayır | — | — | — | — | — | Kullanıcının soyadı |
| `eposta` | `VARCHAR(254)` | 254 karakter | Evet | — | — | — | uq_kul_local_email (kısmi) | — | Yerel hesabın giriş adresi |
| `parola_hash` | `VARCHAR(60)` | 60 karakter | Evet | — | — | — | — | ck_kul_local_credentials | Yerel BCrypt parola özeti |
| `unvan` | `VARCHAR(100)` | 100 karakter | Evet | — | — | — | — | — | Yerel personel unvanı |
| `telefon` | `VARCHAR(32)` | 32 karakter | Evet | — | — | — | — | — | Mobil profil telefonu, alan sahipliği onaya tabi |
| `profil_fotografi_referansi` | `VARCHAR(512)` | 512 karakter | Evet | — | — | — | — | — | Yetkili profil görselinin özel nesne anahtarı |
| `aktif_mi` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | CRM hesap etkinliği |
| `mobil_erisim_aktif_mi` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | CRM tarafından doğrulanan mobil erişim |
| `crm_oturum_surumu` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | Son doğrulanan CRM oturum sürümü, bilinmiyorsa giriş engellenir |
| `son_giris_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | Son başarılı mobil giriş |
| `son_senkronizasyon_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | Son başarılı CRM eşitlemesi |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Kayıt oluşturma anı |
| `guncellenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Son yerel değişiklik anı |

## roller

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `rol_kodu` | `VARCHAR(32)` | 32 karakter | Hayır | — | — | — | uq_rol_1 | ck_rol_1 | Mobil rol kodu |
| `rol_adi` | `VARCHAR(80)` | 80 karakter | Hayır | — | — | — | — | — | Görüntülenen rol adı |
| `aciklama` | `TEXT` | değişken | Evet | — | — | — | — | — | Rol kapsamı |

## kullanici_rolleri

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | Evet | fk_kr_2, fk_kr_3 | uq_kr_1 | — | Yerel şirket kimliği |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | Evet | fk_kr_3 | uq_kr_1 | — | Mobil kullanıcı |
| `rol_id` | `BIGINT` | 64 bit | Hayır | — | Evet | fk_kr_1 | — | — | Ortak rol sözlüğündeki kayıt |
| `atanma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Eşlemenin uygulanma anı |

## mobil_oturumlar

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `UUID` | 128 bit | Hayır | — | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_ot_1, fk_ot_2, fk_ot_3 | — | — | Yerel şirket kimliği |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_ot_1, fk_ot_3 | — | — | Oturum sahibi |
| `cihaz_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_ot_1 | — | — | Oturumun kayıtlı cihazı |
| `refresh_token_hash` | `VARCHAR(128)` | 128 karakter | Hayır | — | — | — | uq_ot_1 | — | Sunucu tarafından üretilen token doğrulama özeti |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | ck_ot_1 | Oturum açılışı |
| `son_etkinlik_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Son doğrulanmış etkinlik |
| `sona_erme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | — | — | — | — | ck_ot_1 | Oturumun son geçerlilik anı |
| `iptal_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_ot_2 | Oturum iptal anı |
| `iptal_nedeni` | `VARCHAR(64)` | 64 karakter | Evet | — | — | — | — | ck_ot_2 | İptalin güvenli neden kodu |

## mobil_cihazlar

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | uq_cih_2 | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_cih_1, fk_cih_2 | uq_cih_1, uq_cih_2 | — | Yerel şirket kimliği |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_cih_2 | uq_cih_1, uq_cih_2 | — | Cihazın mobil sahibi |
| `cihaz_kimligi` | `VARCHAR(128)` | 128 karakter | Hayır | — | — | — | uq_cih_1 | — | Uygulama kurulumuna özgü kimlik |
| `cihaz_adi` | `VARCHAR(120)` | 120 karakter | Evet | — | — | — | — | — | Görüntülenen cihaz adı |
| `platform` | `VARCHAR(8)` | 8 karakter | Hayır | — | — | — | — | ck_cih_1 | Cihaz platformu |
| `isletim_sistemi_surumu` | `VARCHAR(40)` | 40 karakter | Evet | — | — | — | — | — | Cihaz işletim sistemi sürümü |
| `uygulama_surumu` | `VARCHAR(40)` | 40 karakter | Evet | — | — | — | — | — | Kurulu mobil uygulama sürümü |
| `bildirim_tokeni` | `BYTEA` | değişken | Evet | — | — | — | — | — | Şifreli push tokenı ve şifreleme zarfı |
| `aktif_mi` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | Cihazın etkinliği |
| `son_etkinlik_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Cihazın son etkinlik anı |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | İlk cihaz kaydı |

## gorevler

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | uq_gor_2 | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_gor_1, fk_gor_2 | uq_gor_1, uq_gor_2 | — | Yerel şirket kimliği |
| `crm_gorev_id` | `BIGINT` | 64 bit | Evet | — | — | — | uq_gor_1 | — | CRM görev kimliği. Bağımsız yerel görevlerde boş kalır. |
| `crm_musteri_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | CRM müşteri kimliği |
| `crm_asansor_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | CRM asansör kimliği |
| `crm_bakim_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | Bağlı CRM bakım kaydı |
| `crm_destek_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | Bağlı CRM destek talebi |
| `atanan_kullanici_id` | `BIGINT` | 64 bit | Evet | — | — | fk_gor_1 | — | — | Geçerli mobil atama eşlemesi |
| `gorev_no` | `VARCHAR(64)` | 64 karakter | Hayır | — | — | — | — | — | CRM görev numarası |
| `baslik` | `VARCHAR(240)` | 240 karakter | Hayır | — | — | — | — | — | CRM görev başlığı |
| `aciklama` | `TEXT` | değişken | Evet | — | — | — | — | — | CRM görev açıklaması |
| `gorev_turu` | `VARCHAR(16)` | 16 karakter | Hayır | — | — | — | — | ck_gor_3 | CRM görev türü |
| `oncelik` | `VARCHAR(8)` | 8 karakter | Hayır | — | — | — | — | ck_gor_2 | CRM görev önceliği |
| `crm_durumu` | `VARCHAR(24)` | 24 karakter | Hayır | — | — | — | — | ck_gor_1 | CRM’nin doğruladığı görev durumu |
| `mobil_durumu` | `VARCHAR(32)` | 32 karakter | Hayır | `'TASLAK'` | — | — | — | ck_gor_4 | Yerel çalışma durumu |
| `crm_version` | `BIGINT` | 64 bit | Hayır | — | — | — | — | ck_gor_5 | CRM görev sürümü |
| `planlanan_baslangic` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | Planlanan görev başlangıcı |
| `son_tarih` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | Görevin son zamanı |
| `baslama_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | Mobil çalışma başlangıcı |
| `bitis_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | Mobil çalışma bitişi |
| `son_senkronizasyon_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | — | — | — | — | — | CRM izdüşümünün son doğrulanması |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | İzdüşüm oluşturma anı |
| `guncellenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | İzdüşüm veya yerel çalışma güncellemesi |

## gorev_islem_gecmisi

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_gis_1, fk_gis_2, fk_gis_3 | — | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_gis_3 | — | — | İşlemin görevi |
| `kullanici_id` | `BIGINT` | 64 bit | Evet | — | — | fk_gis_2 | — | — | Yerel aktör, sistem veya eşlenmemiş CRM aktöründe boş |
| `islem_turu` | `VARCHAR(48)` | 48 karakter | Hayır | — | — | — | — | — | İşlem ve durum alanı kodu |
| `onceki_durum` | `VARCHAR(32)` | 32 karakter | Evet | — | — | — | — | — | İşlem türüyle belirlenen sözlükte önceki durum |
| `yeni_durum` | `VARCHAR(32)` | 32 karakter | Evet | — | — | — | — | — | İşlem türüyle belirlenen sözlükte yeni durum |
| `aciklama` | `TEXT` | değişken | Evet | — | — | — | — | — | Asgari işlem açıklaması |
| `islem_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | İşlemin kaydedilme anı |
| `crm_islem_referansi` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | CRM görev işlem kimliği |

## bakim_formlari

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_bak_1, fk_bak_2, fk_bak_3 | uq_bak_1 | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_bak_3 | uq_bak_1 | — | Bakım çalışmasının görevi |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_bak_2 | — | — | Revizyonu oluşturan teknisyen |
| `crm_bakim_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | V4 ile bağımsız bakımlarda boş kalabilen kaynak kimlik |
| `taslak_kilit_surumu` | `BIGINT` | 64 bit | Hayır | `0` | — | — | — | Sıfır veya pozitif | Eşzamanlı taslak güncellemeleri için artan sürüm |
| `mobil_taslak` | `JSONB` | değişken | Hayır | `{}` | — | — | — | JSON nesnesi | PDD-011 formunun kayıtlı taslağı |
| `bakim_turu` | `VARCHAR(48)` | 48 karakter | Evet | — | — | — | — | — | CRM eşlemesi bekleyen bakım türü |
| `baslangic_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_bak_5 | Fiili bakım başlangıcı |
| `bitis_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_bak_5 | Fiili bakım bitişi |
| `gerceklesen_sure_dakika` | `INTEGER` | 32 bit | Evet | — | — | — | — | ck_bak_1 | Backend’in başlangıç ve bitişten hesapladığı tam dakika |
| `yapilan_islemler` | `TEXT` | değişken | Evet | — | — | — | — | — | Bakımda yapılan işlemler |
| `tespit_edilen_sorunlar` | `TEXT` | değişken | Evet | — | — | — | — | — | Tespit edilen sorunlar |
| `sonuc` | `TEXT` | değişken | Evet | — | — | — | — | — | Teknisyenin bakım sonucu |
| `form_durumu` | `VARCHAR(16)` | 16 karakter | Hayır | `'TASLAK'` | — | — | — | ck_bak_4 | Revizyonun yerel yazılabilirlik durumu |
| `crm_version` | `BIGINT` | 64 bit | Hayır | — | — | — | — | ck_bak_2 | Formun temel aldığı CRM bakım sürümü |
| `form_surumu` | `INTEGER` | 32 bit | Hayır | — | — | — | uq_bak_1 | ck_bak_3 | Görevdeki bakım formu revizyon numarası |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Revizyon oluşturma anı |
| `guncellenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Revizyon son güncellemesi |

## ariza_mudahale_formlari

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_arz_1, fk_arz_2, fk_arz_3 | uq_arz_1 | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_arz_3 | uq_arz_1 | — | Müdahalenin görevi |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_arz_2 | — | — | Revizyonu oluşturan teknisyen |
| `crm_destek_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | Kaynak destek kimliği. Bağımsız yerel formlarda boş kalır. |
| `taslak_kilit_surumu` | `BIGINT` | 64 bit | Hayır | `0` | — | — | — | Sıfır veya pozitif | Eşzamanlı taslak güncellemeleri için artan sürüm |
| `mobil_taslak` | `JSONB` | değişken | Hayır | `{}` | — | — | — | JSON nesnesi | Kaydedilmiş arıza ve servis taslağı |
| `ariza_tanimi` | `TEXT` | değişken | Evet | — | — | — | — | — | Müdahaleye konu arıza |
| `ariza_nedeni` | `TEXT` | değişken | Evet | — | — | — | — | — | Saha personelinin tespit ettiği neden |
| `yapilan_mudahale` | `TEXT` | değişken | Evet | — | — | — | — | — | Uygulanan müdahale |
| `cozum_aciklamasi` | `TEXT` | değişken | Evet | — | — | — | — | — | Müdahale sonucu açıklaması |
| `baslangic_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_arz_5 | Müdahale başlangıcı |
| `bitis_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_arz_5 | Müdahale bitişi |
| `cozum_durumu` | `VARCHAR(16)` | 16 karakter | Evet | — | — | — | — | ck_arz_1 | Yerel saha sonucu, CRM destek statüsünden bağımsız |
| `form_durumu` | `VARCHAR(16)` | 16 karakter | Hayır | `'TASLAK'` | — | — | — | ck_arz_4 | Revizyonun yerel yazılabilirlik durumu |
| `crm_version` | `BIGINT` | 64 bit | Hayır | — | — | — | — | ck_arz_2 | Formun temel aldığı CRM destek sürümü |
| `form_surumu` | `INTEGER` | 32 bit | Hayır | — | — | — | uq_arz_1 | ck_arz_3 | Görevdeki müdahale formu revizyon numarası |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Revizyon oluşturma anı |
| `guncellenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Revizyon son güncellemesi |

## kontrol_listeleri

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | uq_kl_1 | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_kl_1, fk_kl_2 | uq_kl_1 | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_kl_2 | — | — | Listenin görevi |
| `baslik` | `VARCHAR(200)` | 200 karakter | Hayır | — | — | — | — | — | Kontrol listesi başlığı |
| `aciklama` | `TEXT` | değişken | Evet | — | — | — | — | — | Liste kapsamı |
| `liste_turu` | `VARCHAR(24)` | 24 karakter | Hayır | — | — | — | — | — | Kontrol şablonu tür kodu |
| `sablon_surumu` | `INTEGER` | 32 bit | Hayır | — | — | — | — | ck_kl_1 | Kopyalanan şablon sürümü |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Liste oluşturma anı |

## kontrol_listesi_maddeleri

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | uq_km_2 | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_km_1, fk_km_2 | uq_km_1, uq_km_2 | — | Yerel şirket kimliği |
| `kontrol_listesi_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_km_1 | uq_km_1 | — | Maddenin üst listesi |
| `crm_kontrol_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | CRM kaynaklı görev kontrolü kimliği |
| `baslik` | `VARCHAR(240)` | 240 karakter | Hayır | — | — | — | — | — | Maddenin görüntülenen adı |
| `aciklama` | `TEXT` | değişken | Evet | — | — | — | — | — | Maddeye ilişkin talimat |
| `zorunlu_mu` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | Gönderim öncesi yanıt zorunluluğu |
| `uygulanamaz_izinli` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | Maddenin Uygulanamaz sonucunu kabul etmesi |
| `guvenlik_kontrolu` | `BOOLEAN` | — | Evet | — | — | — | — | — | true güvenlik kontrolü, false güvenlik dışı kontrol, NULL sınıflandırılmamış madde |
| `cevap_turu` | `VARCHAR(12)` | 12 karakter | Hayır | — | — | — | — | ck_km_2 | Cevap doğrulamasında kullanılan tür |
| `sira_no` | `INTEGER` | 32 bit | Hayır | — | — | — | uq_km_1 | ck_km_1 | Liste içindeki sıra |

## kontrol_listesi_cevaplari

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_kc_1, fk_kc_2, fk_kc_3 | uq_kc_1 | — | Yerel şirket kimliği |
| `kontrol_maddesi_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_kc_1 | uq_kc_1 | — | Yanıtlanan madde |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_kc_3 | — | — | Yanıtı veren son yetkili kişi |
| `cevap` | `JSONB` | değişken | Hayır | — | — | — | — | ck_kc_1 | Madde türüne uygun JSON skaler değer |
| `bakim_ayrintilari` | `JSONB` | değişken | Hayır | `{}` | — | — | — | JSON nesnesi | PDD-011 uygunsuzluk, müdahale ve yeniden kontrol ayrıntıları |
| `aciklama` | `TEXT` | değişken | Evet | — | — | — | — | — | Yanıt açıklaması |
| `tamamlanma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | — | — | — | — | — | Geçerli yanıtın kaydedildiği an |
| `guncellenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Yanıtın son değişikliği |

## kullanilan_malzemeler

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_mal_1, fk_mal_2, fk_mal_3 | — | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_mal_3 | — | — | Tüketimin kaydedildiği görev |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_mal_2 | — | — | Tüketimi kaydeden personel |
| `malzeme_adi` | `VARCHAR(200)` | 200 karakter | Hayır | — | — | — | — | — | Kullanılan malzemenin adı |
| `miktar` | `NUMERIC(12,3)` | 12,3 | Hayır | — | — | — | — | ck_mal_1 | Kullanılan miktar |
| `birim` | `VARCHAR(24)` | 24 karakter | Hayır | — | — | — | — | — | Miktarın ölçü birimi |
| `birim_maliyet` | `NUMERIC(12,2)` | 12,2 | Evet | — | — | — | — | ck_mal_2 | Birim maliyeti, para birimi sözleşmesi bekleniyor |
| `aciklama` | `TEXT` | değişken | Evet | — | — | — | — | — | Tüketim açıklaması |
| `kullanim_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | — | — | — | — | — | Tüketim anı |

## saha_notlari

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_not_1, fk_not_2, fk_not_3 | — | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_not_3 | — | — | Notun görevi |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_not_2 | — | — | Notun yazarı |
| `not_metni` | `TEXT` | değişken | Hayır | — | — | — | — | ck_not_1 | Saha notunun içeriği |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Notun oluşturulma anı |
| `guncellenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Notun son değişikliği |

## saha_fotograflari

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_fot_1, fk_fot_2, fk_fot_3 | — | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_fot_3 | — | — | Fotoğrafın operasyon görevi |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_fot_2 | — | — | Fotoğrafı yükleyen personel |
| `fotograf_kategorisi` | `VARCHAR(8)` | 8 karakter | Hayır | — | — | — | — | ck_fot_1 | Fotoğrafın operasyon bağlamı |
| `dosya_adi` | `VARCHAR(255)` | 255 karakter | Hayır | — | — | — | — | — | Temizlenmiş görüntüleme adı |
| `mime_type` | `VARCHAR(16)` | 16 karakter | Hayır | — | — | — | — | ck_fot_2 | Sunucunun doğruladığı MIME türü |
| `dosya_boyutu` | `BIGINT` | 64 bit | Hayır | — | — | — | — | ck_fot_3 | Bayt cinsinden doğrulanan boyut |
| `depolama_referansi` | `VARCHAR(512)` | 512 karakter | Hayır | — | — | — | — | — | Özel nesnenin kalıcı iç anahtarı |
| `dosya_checksum` | `VARCHAR(64)` | 64 karakter | Hayır | — | — | — | — | ck_fot_6 | İçeriğin küçük harfli onaltılık SHA-256 özeti |
| `crm_dosya_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | ck_fot_4 | CRM’nin kabul ettiği dosya kimliği |
| `aktarim_durumu` | `VARCHAR(32)` | 32 karakter | Hayır | `'BEKLIYOR'` | — | — | — | ck_fot_4, ck_fot_7 | CRM’ye aktarım sonucu |
| `cekilme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | Biliniyorsa fotoğrafın çekildiği an |
| `yuklenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Mobil depolamaya başarılı yükleme anı |
| `crm_dosya_kaynagi` | `VARCHAR(24)` | 24 karakter | Evet | — | — | — | — | ck_fot_4, ck_fot_5 | CRM dosya kimliğinin kaynak koleksiyonu |

## musteri_imzalari

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_imz_1, fk_imz_2, fk_imz_3, fk_imz_4, fk_imz_5 | — | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_imz_3, fk_imz_4, fk_imz_5 | — | — | İmzalanan operasyonun görevi |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_imz_2 | — | — | İmzayı teslim alan personel |
| `imzalayan_adi` | `VARCHAR(200)` | 200 karakter | Evet | — | — | — | — | — | İmzalayanın beyan ettiği ad |
| `imza_depolama_referansi` | `VARCHAR(512)` | 512 karakter | Evet | — | — | — | — | — | İmzanın özel nesne anahtarı |
| `imza_checksum` | `VARCHAR(64)` | 64 karakter | Evet | — | — | — | — | ck_imz_1 | İçeriğin küçük harfli onaltılık SHA-256 özeti |
| `onaylanan_form_surumu` | `INTEGER` | 32 bit | Hayır | — | — | — | — | ck_imz_2 | İmzalanan form revizyonu |
| `imza_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | — | İmzanın alındığı an |
| `aktarim_durumu` | `VARCHAR(32)` | 32 karakter | Hayır | `'BEKLIYOR'` | — | — | — | ck_imz_3 | İmza aktarım sonucu |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | İmzanın kaydedildiği an |
| `bakim_form_surumu` | `INTEGER` | 32 bit | Evet | — | — | fk_imz_4 | — | ck_imz_2 | İmzalanan bakım revizyonu için tipli FK bileşeni |
| `ariza_form_surumu` | `INTEGER` | 32 bit | Evet | — | — | fk_imz_5 | — | ck_imz_2 | İmzalanan müdahale revizyonu için tipli FK bileşeni |

## onay_islemleri

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_ony_1, fk_ony_2, fk_ony_3, fk_ony_4, fk_ony_5, fk_ony_6 | uq_ony_1 | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_ony_4, fk_ony_5, fk_ony_6 | uq_ony_1 | — | Değerlendirilen görev |
| `gonderen_kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_ony_1 | — | — | Gönderimi yapan personel |
| `degerlendiren_kullanici_id` | `BIGINT` | 64 bit | Evet | — | — | fk_ony_2 | — | — | Mobil karşılığı varsa CRM kararının aktörü |
| `form_surumu` | `INTEGER` | 32 bit | Hayır | — | — | — | uq_ony_1 | ck_ony_5 | Görev genelinde monoton gönderim numarası, tipli form revizyonundan bağımsız |
| `onay_durumu` | `VARCHAR(24)` | 24 karakter | Hayır | `'YEREL_BEKLIYOR'` | — | — | — | ck_ony_3, ck_ony_4 | Gönderimin değerlendirme durumu |
| `degerlendirme_aciklamasi` | `TEXT` | değişken | Evet | — | — | — | — | — | CRM kararının asgari açıklaması |
| `crm_onay_referansi` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | CRM tarafından döndürülen karar referansı |
| `gonderilme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Mobil gönderim anı |
| `degerlendirme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_ony_4 | CRM tarafından doğrulanan karar zamanı |
| `bakim_form_surumu` | `INTEGER` | 32 bit | Evet | — | — | fk_ony_5 | — | ck_ony_1 | Gönderilen bakım revizyonu için tipli FK bileşeni |
| `ariza_form_surumu` | `INTEGER` | 32 bit | Evet | — | — | fk_ony_6 | — | ck_ony_1 | Gönderilen müdahale revizyonu için tipli FK bileşeni |
| `gonderim_icerigi` | `JSONB` | değişken | Hayır | — | — | — | — | ck_ony_2 | Sürümlü değişmez saha anlık görüntüsü, medya için yalnızca yerel kimlikler |

## bildirimler

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_bil_1, fk_bil_2, fk_bil_3 | uq_bil_1 | — | Yerel şirket kimliği |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_bil_2 | uq_bil_1 | — | Bildirim alıcısı |
| `gorev_id` | `BIGINT` | 64 bit | Evet | — | — | fk_bil_3 | — | — | Bildirim konusu olan görev |
| `bildirim_turu` | `VARCHAR(24)` | 24 karakter | Hayır | — | — | — | — | ck_bil_1 | Bildirim olayının kategorisi |
| `baslik` | `VARCHAR(160)` | 160 karakter | Hayır | — | — | — | — | — | Bildirim başlığı |
| `mesaj` | `TEXT` | değişken | Hayır | — | — | — | — | — | Uygulama içi asgari mesaj |
| `olay_kimligi` | `UUID` | 128 bit | Hayır | — | — | — | uq_bil_1 | — | Tekilleştirmede kullanılan kararlı olay kimliği |
| `okundu_mu` | `BOOLEAN` | — | Hayır | `false` | — | — | — | ck_bil_2 | Alıcının okuma durumu |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Olayın yerel kayda alınması |
| `okunma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_bil_2 | Bildirim ilk okunduğu an |

## bildirim_tercihleri

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_bt_1, fk_bt_2 | uq_bt_1 | — | Yerel şirket kimliği |
| `kullanici_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_bt_2 | uq_bt_1 | — | Tercih sahibi |
| `gorev_bildirimleri` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | Görev alım tercihi |
| `bakim_hatirlatmalari` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | Bakım hatırlatma tercihi |
| `ariza_bildirimleri` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | Arıza bildirimi tercihi |
| `onay_bildirimleri` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | Onay bildirimi tercihi |
| `push_bildirimleri` | `BOOLEAN` | — | Hayır | `false` | — | — | — | — | Push kanalının açık olması |
| `guncellenme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Tercihlerin son değişikliği |

## entegrasyon_kuyrugu

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | uq_ek_2 | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_ek_1, fk_ek_2, fk_ek_3 | uq_ek_2 | — | Yerel şirket kimliği |
| `gorev_id` | `BIGINT` | 64 bit | Evet | — | — | fk_ek_3 | — | — | Komutun yerel görevi, CRM oluşturma öncesi boş olabilir |
| `kullanici_id` | `BIGINT` | 64 bit | Evet | — | — | fk_ek_2 | — | — | Komutu başlatan aktör, sistem komutunda boş |
| `komut_kimligi` | `UUID` | 128 bit | Hayır | — | — | — | uq_ek_1 | — | Aynı komutun tüm denemelerinde kullanılan idempotency kimliği |
| `korelasyon_kimligi` | `UUID` | 128 bit | Hayır | — | — | — | uq_ek_2 | — | İlişkili komut ve log zincirinin kimliği |
| `islem_turu` | `VARCHAR(48)` | 48 karakter | Hayır | — | — | — | — | — | Sürümü belirli komut türü |
| `hedef_kaynak_turu` | `VARCHAR(12)` | 12 karakter | Hayır | — | — | — | — | ck_ek_1 | CRM kaynak türü |
| `hedef_crm_id` | `BIGINT` | 64 bit | Evet | — | — | — | — | — | Hedef CRM kimliği, oluşturma öncesi boş |
| `beklenen_crm_version` | `BIGINT` | 64 bit | Evet | — | — | — | — | ck_ek_3 | Hedef CRM sürümü, oluşturma öncesi boş |
| `payload` | `JSONB` | değişken | Hayır | — | — | — | — | ck_ek_2 | Şeması doğrulanan ve asgari veri içeren komut gövdesi |
| `durum` | `VARCHAR(32)` | 32 karakter | Hayır | `'BEKLIYOR'` | — | — | — | ck_ek_5, ck_ek_6, ck_ek_7, ck_ek_8 | Teslimat aşaması |
| `deneme_sayisi` | `INTEGER` | 32 bit | Hayır | `0` | — | — | — | ck_ek_4 | Başlatılmış teslimat denemesi sayısı |
| `sonraki_deneme_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | `CURRENT_TIMESTAMP` | — | — | — | ck_ek_8 | Planlanan teslimat zamanı |
| `son_hata_kodu` | `VARCHAR(64)` | 64 karakter | Evet | — | — | — | — | — | Son güvenli hata kodu |
| `olusturulma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Komutun atomik olarak sıraya alındığı an |
| `tamamlanma_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_ek_6 | Terminal duruma geçiş anı |
| `kiralama_kimligi` | `UUID` | 128 bit | Evet | — | — | — | — | ck_ek_7 | İşleyici sahipliğinin her denemede yenilenen kimliği |
| `kiralama_bitis_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Evet | — | — | — | — | ck_ek_7 | İşleyici sahipliğinin son geçerlilik anı |

## entegrasyon_kayitlari

| Sütun adı | Veri tipi | Uzunluk veya hassasiyet | Nullable | Varsayılan değer | PK | FK | UNIQUE | CHECK | Açıklama |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `id` | `BIGINT` | 64 bit | Hayır | `GENERATED ALWAYS AS IDENTITY` | Evet | — | — | — | Yerel birincil kimlik |
| `organizasyon_id` | `BIGINT` | 64 bit | Hayır | — | — | fk_el_1, fk_el_2 | — | — | Yerel şirket kimliği |
| `kuyruk_id` | `BIGINT` | 64 bit | Evet | — | — | fk_el_1 | — | — | Giden işlemin yerel komutu, bağımsız gelen işlemde boş |
| `korelasyon_kimligi` | `UUID` | 128 bit | Hayır | — | — | fk_el_1 | — | — | Komut zincirinin veya gelen çağrının korelasyon kimliği |
| `islem_turu` | `VARCHAR(48)` | 48 karakter | Hayır | — | — | — | — | — | Entegrasyon adımının türü |
| `aktarim_yonu` | `VARCHAR(8)` | 8 karakter | Hayır | — | — | — | — | ck_el_1 | Gelen veya giden aktarım ayrımı |
| `sonuc` | `VARCHAR(16)` | 16 karakter | Hayır | — | — | — | — | ck_el_2 | Deneme sonucu sınıfı |
| `http_durum_kodu` | `INTEGER` | 32 bit | Evet | — | — | — | — | ck_el_3 | HTTP cevabı alındıysa durum kodu |
| `hata_kodu` | `VARCHAR(64)` | 64 karakter | Evet | — | — | — | — | — | Güvenli ve sınıflandırılmış hata kodu |
| `hata_aciklamasi` | `TEXT` | değişken | Evet | — | — | — | — | — | Ham HTTP içeriği içermeyen tanı açıklaması |
| `islem_suresi_ms` | `INTEGER` | 32 bit | Hayır | — | — | — | — | ck_el_4 | Ölçülen süre, milisaniye |
| `islem_tarihi` | `TIMESTAMPTZ` | mikrosaniye | Hayır | `CURRENT_TIMESTAMP` | — | — | — | — | Denemenin kayda alındığı an |

## V6 ve V7 ekleri

[Dosya alanları](../modules/photo-document-management/05-photo-document-management-database-mapping.md) ve [malzeme alanları](../modules/material-management/05-material-management-database-mapping.md) yeni ilişkileri tanımlar. V1 fotoğraf sınırı V6 ile 10485760 bayta çıktı. fotograf_kategorisi varchar(32) oldu. dosya_id ve istek_id UUID, madde_id bigint, silinme ve temizleme timestamptz alanlarıdır. Yeni belge türü application/pdf olur. Malzeme miktarı numeric(12,3) kalır. kullanildi nullable boolean, surum bigint, seri text, sokulme timestamptz ve ayrinti jsonb alanları kullanılır.
