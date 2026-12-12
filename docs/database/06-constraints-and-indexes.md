# Kısıtlamalar ve indeksler

PK ve UNIQUE kendi indeksini oluşturur. FK alt tabloda otomatik indeks oluşturmaz. Nullable ve NOT NULL bilgileri [veri sözlüğündedir](03-data-dictionary.md). FK hedefleri [ilişkiler kataloğundadır](04-database-relationships.md).

## PK ve UNIQUE

| Tablo | PK | UNIQUE |
| --- | --- | --- |
| `organizasyonlar` | `id` | `uq_org_1` (`crm_organizasyon_id`) |
| `kullanicilar` | `id` | `uq_kul_1` (`organizasyon_id,crm_kullanici_id`)<br>`uq_kul_2` (`organizasyon_id,id`) |
| `roller` | `id` | `uq_rol_1` (`rol_kodu`) |
| `kullanici_rolleri` | `organizasyon_id, kullanici_id, rol_id` | `uq_kr_1` (`organizasyon_id,kullanici_id`) |
| `mobil_oturumlar` | `id` | `uq_ot_1` (`refresh_token_hash`) |
| `mobil_cihazlar` | `id` | `uq_cih_1` (`organizasyon_id,kullanici_id,cihaz_kimligi`)<br>`uq_cih_2` (`organizasyon_id,kullanici_id,id`) |
| `gorevler` | `id` | `uq_gor_1` (`organizasyon_id,crm_gorev_id`)<br>`uq_gor_2` (`organizasyon_id,id`) |
| `gorev_islem_gecmisi` | `id` | — |
| `bakim_formlari` | `id` | `uq_bak_1` (`organizasyon_id,gorev_id,form_surumu`) |
| `ariza_mudahale_formlari` | `id` | `uq_arz_1` (`organizasyon_id,gorev_id,form_surumu`) |
| `kontrol_listeleri` | `id` | `uq_kl_1` (`organizasyon_id,id`) |
| `kontrol_listesi_maddeleri` | `id` | `uq_km_1` (`organizasyon_id,kontrol_listesi_id,sira_no`)<br>`uq_km_2` (`organizasyon_id,id`) |
| `kontrol_listesi_cevaplari` | `id` | `uq_kc_1` (`organizasyon_id,kontrol_maddesi_id`) |
| `kullanilan_malzemeler` | `id` | — |
| `saha_notlari` | `id` | — |
| `saha_fotograflari` | `id` | — |
| `musteri_imzalari` | `id` | — |
| `onay_islemleri` | `id` | `uq_ony_1` (`organizasyon_id,gorev_id,form_surumu`) |
| `bildirimler` | `id` | `uq_bil_1` (`organizasyon_id,kullanici_id,olay_kimligi`) |
| `bildirim_tercihleri` | `id` | `uq_bt_1` (`organizasyon_id,kullanici_id`) |
| `entegrasyon_kuyrugu` | `id` | `uq_ek_1` (`komut_kimligi`)<br>`uq_ek_2` (`organizasyon_id,id,korelasyon_kimligi`) |
| `entegrasyon_kayitlari` | `id` | — |

Üst tablodaki bileşik UNIQUE’ler tenant kapsamlı FK hedefi sağlar. İş anahtarları CRM kimliğini, kullanıcı başına rol/tercihi, liste sırasını, güncel yanıtı, form revizyonunu, olay ve komut kimliğini tekilleştirir.

PDD-007-B V3, kuruluş ve kullanıcı CRM kimliklerini nullable yapar. Mevcut benzersizlik kuralları dolu CRM kimliklerinde uygulanmaya devam eder. `uq_kul_local_email`, `parola_hash IS NOT NULL` koşuluyla `lower(btrim(eposta))` değerini genel olarak tekilleştirir. `ck_kul_local_credentials` yerel parola özeti bulunan kayıtlarda boş olmayan e-posta ve BCrypt biçimi gerektirir.

## CHECK

| Tablo | Kısıt | Koşul |
| --- | --- | --- |
| `roller` | `ck_rol_1` | `rol_kodu IN ('COMPANY_ADMIN','FIELD_PERSONNEL')` |
| `mobil_oturumlar` | `ck_ot_1` | `sona_erme_tarihi > olusturulma_tarihi` |
| `mobil_oturumlar` | `ck_ot_2` | `(iptal_tarihi IS NULL) = (iptal_nedeni IS NULL)` |
| `mobil_cihazlar` | `ck_cih_1` | `platform IN ('ANDROID','IOS')` |
| `gorevler` | `ck_gor_1` | `crm_durumu IN ('acik','atandi','devam_ediyor','sorun_devam_ediyor','onay_bekliyor','duzeltme_bekliyor','tamamlandi','kapatildi','iptal_edildi')` |
| `gorevler` | `ck_gor_2` | `oncelik IN ('dusuk','orta','yuksek','kritik')` |
| `gorevler` | `ck_gor_3` | `gorev_turu IN ('bakim','ariza','kontrol','montaj','muayene','ziyaret','malzeme','idari','diger')` |
| `gorevler` | `ck_gor_4` | `mobil_durumu IN ('TASLAK','CALISILIYOR','GONDERIM_BEKLIYOR','DONDURULDU','DUZELTME_TASLAGI')` |
| `gorevler` | `ck_gor_5` | `crm_version >= 0` |
| `bakim_formlari` | `ck_bak_1` | `gerceklesen_sure_dakika >= 0` |
| `bakim_formlari` | `ck_bak_2` | `crm_version >= 0` |
| `bakim_formlari` | `ck_bak_3` | `form_surumu > 0` |
| `bakim_formlari` | `ck_bak_4` | `form_durumu IN ('TASLAK','DONDURULDU')` |
| `bakim_formlari` | `ck_bak_5` | `bitis_tarihi IS NULL OR (baslangic_tarihi IS NOT NULL AND bitis_tarihi >= baslangic_tarihi)` |
| `ariza_mudahale_formlari` | `ck_arz_1` | `cozum_durumu IN ('COZULDU','COZULEMEDI','PARCA_BEKLIYOR')` |
| `ariza_mudahale_formlari` | `ck_arz_2` | `crm_version >= 0` |
| `ariza_mudahale_formlari` | `ck_arz_3` | `form_surumu > 0` |
| `ariza_mudahale_formlari` | `ck_arz_4` | `form_durumu IN ('TASLAK','DONDURULDU')` |
| `ariza_mudahale_formlari` | `ck_arz_5` | `bitis_tarihi IS NULL OR (baslangic_tarihi IS NOT NULL AND bitis_tarihi >= baslangic_tarihi)` |
| `kontrol_listeleri` | `ck_kl_1` | `sablon_surumu > 0` |
| `kontrol_listesi_maddeleri` | `ck_km_1` | `sira_no > 0` |
| `kontrol_listesi_maddeleri` | `ck_km_2` | `cevap_turu IN ('BOOLEAN','METIN','SAYI')` |
| `kontrol_listesi_cevaplari` | `ck_kc_1` | `jsonb_typeof(cevap) IN ('boolean','string','number')` |
| `kullanilan_malzemeler` | `ck_mal_1` | `miktar > 0` |
| `kullanilan_malzemeler` | `ck_mal_2` | `birim_maliyet >= 0` |
| `saha_notlari` | `ck_not_1` | `not_metni ~ '[^[:space:]]'` |
| `saha_fotograflari` | `ck_fot_1` | `fotograf_kategorisi IN ('ONCESI','SONRASI','ARIZA','BAKIM','DIGER')` |
| `saha_fotograflari` | `ck_fot_2` | `mime_type IN ('image/jpeg','image/png')` |
| `saha_fotograflari` | `ck_fot_3` | `dosya_boyutu BETWEEN 1 AND 5242880` |
| `saha_fotograflari` | `ck_fot_4` | `(crm_dosya_id IS NULL) = (crm_dosya_kaynagi IS NULL) AND (aktarim_durumu <> 'KABUL' OR crm_dosya_id IS NOT NULL)` |
| `saha_fotograflari` | `ck_fot_5` | `crm_dosya_kaynagi IN ('gorev_dosyalari','destek_fotograflari')` |
| `saha_fotograflari` | `ck_fot_6` | `dosya_checksum ~ '^[0-9a-f]{64}$'` |
| `saha_fotograflari` | `ck_fot_7` | `aktarim_durumu IN ('BEKLIYOR','GONDERILIYOR','KABUL','BASARISIZ','CATISMA','UYARLAMA_BEKLIYOR')` |
| `musteri_imzalari` | `ck_imz_1` | `imza_checksum ~ '^[0-9a-f]{64}$'` |
| `musteri_imzalari` | `ck_imz_2` | `num_nonnulls(bakim_form_surumu, ariza_form_surumu) = 1 AND coalesce(bakim_form_surumu, ariza_form_surumu) = onaylanan_form_surumu` |
| `musteri_imzalari` | `ck_imz_3` | `aktarim_durumu IN ('BEKLIYOR','GONDERILIYOR','KABUL','BASARISIZ','CATISMA','UYARLAMA_BEKLIYOR')` |
| `onay_islemleri` | `ck_ony_1` | `num_nonnulls(bakim_form_surumu, ariza_form_surumu) <= 1` |
| `onay_islemleri` | `ck_ony_2` | `jsonb_typeof(gonderim_icerigi) = 'object'` |
| `onay_islemleri` | `ck_ony_3` | `onay_durumu IN ('YEREL_BEKLIYOR','CRM_BEKLIYOR','CRM_ONAY','CRM_IADE','GECERSIZ')` |
| `onay_islemleri` | `ck_ony_4` | `(onay_durumu IN ('CRM_ONAY','CRM_IADE')) = (degerlendirme_tarihi IS NOT NULL)` |
| `onay_islemleri` | `ck_ony_5` | `form_surumu > 0` |
| `bildirimler` | `ck_bil_1` | `bildirim_turu IN ('GOREV_ATAMA','GOREV_DEGISIKLIK','BAKIM_HATIRLATMA','ARIZA','ONAY_BEKLIYOR','ONAY_SONUCU','DUZELTME')` |
| `bildirimler` | `ck_bil_2` | `okundu_mu = (okunma_tarihi IS NOT NULL)` |
| `entegrasyon_kuyrugu` | `ck_ek_1` | `hedef_kaynak_turu IN ('GOREV','BAKIM','DESTEK','DOSYA','IMZA')` |
| `entegrasyon_kuyrugu` | `ck_ek_2` | `jsonb_typeof(payload) = 'object'` |
| `entegrasyon_kuyrugu` | `ck_ek_3` | `beklenen_crm_version >= 0` |
| `entegrasyon_kuyrugu` | `ck_ek_4` | `deneme_sayisi >= 0` |
| `entegrasyon_kuyrugu` | `ck_ek_5` | `durum IN ('BEKLIYOR','GONDERILIYOR','TEKRAR_BEKLIYOR','KABUL','BASARISIZ','CATISMA','IPTAL')` |
| `entegrasyon_kuyrugu` | `ck_ek_6` | `(durum IN ('KABUL','BASARISIZ','CATISMA','IPTAL')) = (tamamlanma_tarihi IS NOT NULL)` |
| `entegrasyon_kuyrugu` | `ck_ek_7` | `(durum = 'GONDERILIYOR' AND num_nonnulls(kiralama_kimligi, kiralama_bitis_tarihi) = 2) OR (durum <> 'GONDERILIYOR' AND num_nonnulls(kiralama_kimligi, kiralama_bitis_tarihi) = 0)` |
| `entegrasyon_kuyrugu` | `ck_ek_8` | `(durum IN ('BEKLIYOR','TEKRAR_BEKLIYOR')) = (sonraki_deneme_tarihi IS NOT NULL)` |
| `entegrasyon_kayitlari` | `ck_el_1` | `aktarim_yonu IN ('GELEN','GIDEN')` |
| `entegrasyon_kayitlari` | `ck_el_2` | `sonuc IN ('KABUL','HATA','CATISMA','BELIRSIZ')` |
| `entegrasyon_kayitlari` | `ck_el_3` | `http_durum_kodu BETWEEN 100 AND 599` |
| `entegrasyon_kayitlari` | `ck_el_4` | `islem_suresi_ms >= 0` |

Nullable sütunda UNKNOWN sonucu geçerlidir. Zorunlu alanlar NOT NULL ile korunur. Rol, atama, form değişmezliği, geçişler, sürüm, CRM referansları ve zorunlu cevapların gönderime uygunluğu transaction içindeki backend kontrolleridir.

## Ek indeksler

| Tablo | İndeks | Anahtar ve varsa kısmi koşul | Kullanım |
| --- | --- | --- | --- |
| `kullanicilar` | `ix_kul_1` | `organizasyon_id,aktif_mi,soyad,ad` | Tenant personel listesi ve ad sıralaması. |
| `mobil_oturumlar` | `ix_ot_1` | `organizasyon_id,kullanici_id,cihaz_id [iptal_tarihi IS NULL]` | Kullanıcı ve cihaz bazında etkin oturum iptali. |
| `mobil_oturumlar` | `ix_ot_2` | `sona_erme_tarihi [iptal_tarihi IS NULL]` | Süresi dolan etkin oturumların arka plan taraması. |
| `gorevler` | `ix_gor_1` | `organizasyon_id,atanan_kullanici_id,son_tarih` | Personele atanan görev listesi, tarih sırası. |
| `gorevler` | `ix_gor_2` | `organizasyon_id,crm_durumu,son_tarih` | Şirket durum özeti ve durum+tarih filtresi. |
| `gorevler` | `ix_gor_3` | `organizasyon_id,oncelik,son_tarih` | Bağımsız öncelik filtresi ve tarih aralığı. |
| `gorevler` | `ix_gor_4` | `organizasyon_id,son_tarih` | Durum ve öncelik filtresi olmadan tarih aralığı. |
| `gorevler` | `ix_gor_5` | `organizasyon_id,crm_bakim_id [crm_bakim_id IS NOT NULL]` | CRM bakım değişikliğinde yerel işleri bulma. |
| `gorevler` | `ix_gor_6` | `organizasyon_id,crm_destek_id [crm_destek_id IS NOT NULL]` | CRM destek değişikliğinde yerel işleri bulma. |
| `gorev_islem_gecmisi` | `ix_gis_1` | `organizasyon_id,gorev_id,islem_tarihi` | Görevin kronolojik işlem geçmişi. |
| `kontrol_listeleri` | `ix_kl_1` | `organizasyon_id,gorev_id` | Görevin listelerini açma ve gönderim doğrulaması. |
| `kullanilan_malzemeler` | `ix_mal_1` | `organizasyon_id,gorev_id` | Görevde kullanılan malzemeleri listeleme. |
| `saha_notlari` | `ix_not_1` | `organizasyon_id,gorev_id,olusturulma_tarihi` | Görev notlarının kronolojik listesi. |
| `saha_fotograflari` | `ix_fot_1` | `organizasyon_id,gorev_id` | Göreve ait dosyaların listelenmesi. |
| `musteri_imzalari` | `ix_imz_1` | `organizasyon_id,gorev_id,onaylanan_form_surumu` | Görev ve revizyona göre teslim imzalarını açma. |
| `onay_islemleri` | `ix_ony_1` | `organizasyon_id,onay_durumu,gonderilme_tarihi` | Yöneticinin bekleyen gönderim listesi. |
| `bildirimler` | `ix_bil_1` | `organizasyon_id,kullanici_id,olusturulma_tarihi` | Kullanıcı bildirim akışı. |
| `bildirimler` | `ix_bil_2` | `organizasyon_id,kullanici_id [okundu_mu = false]` | Okunmamış bildirim sayacı ve liste. |
| `entegrasyon_kuyrugu` | `ix_ek_1` | `sonraki_deneme_tarihi,id [durum IN ('BEKLIYOR','TEKRAR_BEKLIYOR')]` | Yetkili işleyici için hazır komut taraması. |
| `entegrasyon_kuyrugu` | `ix_ek_2` | `kiralama_bitis_tarihi,id [durum = 'GONDERILIYOR']` | Kirası dolan ve sonucu belirsiz komutların bulunması. |
| `entegrasyon_kuyrugu` | `ix_ek_3` | `organizasyon_id,gorev_id,olusturulma_tarihi` | Göreve bağlı komutların takibi. |
| `entegrasyon_kayitlari` | `ix_el_1` | `organizasyon_id,kuyruk_id,islem_tarihi` | Komut için deneme geçmişi. |
| `entegrasyon_kayitlari` | `ix_el_2` | `organizasyon_id,korelasyon_kimligi,islem_tarihi` | Tenant sınırında uçtan uca işlem inceleme. |

Ek indekslerde PK/UNIQUE anahtarının aynısı yoktur. Boolean alan tek başına indekslenmez. Görev tarih indeksi durum ve öncelik filtresi olmadan çalışır. Kuyruk tarama indeksleri yalnızca ayrı servis yetkisine sahip işleyiciye yöneliktir. Son indeks bileşimi ve alt FK bakım maliyeti gerçek PostgreSQL sorgu planları ile değerlendirilecektir.
