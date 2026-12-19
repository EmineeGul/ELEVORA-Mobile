# Mobil veritabanı ER diyagramı

## PDD-020 kişisel görev geçmişi

Mevcut V10 ilişkileri kullanılır. Gönderim içindeki rapor ve teslim bilgisi JSONB kopyasıdır. Yeni fiziksel ilişki eklenmedi.

```mermaid
erDiagram
    kullanicilar |o--o{ gorevler : atanan
    gorevler ||--o{ gorev_islem_gecmisi : olaylar
    gorevler ||--o{ onay_islemleri : gonderimler
    kullanicilar ||--o{ onay_islemleri : gonderen
    kullanicilar |o--o{ onay_islemleri : degerlendiren
    gorevler |o--o{ bildirimler : bildirimler
```

## V9 ve V10 servis raporu ilişkileri

```mermaid
erDiagram
    gorevler ||--o| servis_raporlari : rapor
    servis_raporlari |o--o{ musteri_imzalari : teslim
    kullanicilar ||--o{ servis_raporlari : hazirlayan
    kullanicilar o|--o{ servis_raporlari : beyan
    gorevler ||--o{ onay_islemleri : gonderimler
```

Görev ve kullanıcı anahtarları organizasyon kimliğiyle birlikte doğrulanır. Gönderimler o andaki servis raporunu JSONB içinde korur.

Üst uç her alt kaydın bağlanabildiği üst kayıt sayısını, alt uç ters yönü gösterir. UK yalnızca tek sütunlu UNIQUE için gösterilir. [Bileşik anahtarlar](04-database-relationships.md)

```mermaid
erDiagram
    organizasyonlar ||..o{ kullanicilar : "fk_kul_1"
    roller ||--o{ kullanici_rolleri : "fk_kr_1"
    organizasyonlar ||--o{ kullanici_rolleri : "fk_kr_2"
    kullanicilar ||--o| kullanici_rolleri : "fk_kr_3"
    mobil_cihazlar ||..o{ mobil_oturumlar : "fk_ot_1"
    organizasyonlar ||..o{ mobil_oturumlar : "fk_ot_2"
    kullanicilar ||..o{ mobil_oturumlar : "fk_ot_3"
    organizasyonlar ||..o{ mobil_cihazlar : "fk_cih_1"
    kullanicilar ||..o{ mobil_cihazlar : "fk_cih_2"
    kullanicilar |o..o{ gorevler : "fk_gor_1"
    organizasyonlar ||..o{ gorevler : "fk_gor_2"
    organizasyonlar ||..o{ gorev_islem_gecmisi : "fk_gis_1"
    kullanicilar |o..o{ gorev_islem_gecmisi : "fk_gis_2"
    gorevler ||..o{ gorev_islem_gecmisi : "fk_gis_3"
    organizasyonlar ||..o{ bakim_formlari : "fk_bak_1"
    kullanicilar ||..o{ bakim_formlari : "fk_bak_2"
    gorevler ||..o{ bakim_formlari : "fk_bak_3"
    organizasyonlar ||..o{ ariza_mudahale_formlari : "fk_arz_1"
    kullanicilar ||..o{ ariza_mudahale_formlari : "fk_arz_2"
    gorevler ||..o{ ariza_mudahale_formlari : "fk_arz_3"
    organizasyonlar ||..o{ kontrol_listeleri : "fk_kl_1"
    gorevler ||..o{ kontrol_listeleri : "fk_kl_2"
    kontrol_listeleri ||..o{ kontrol_listesi_maddeleri : "fk_km_1"
    organizasyonlar ||..o{ kontrol_listesi_maddeleri : "fk_km_2"
    kontrol_listesi_maddeleri ||..o| kontrol_listesi_cevaplari : "fk_kc_1"
    organizasyonlar ||..o{ kontrol_listesi_cevaplari : "fk_kc_2"
    kullanicilar ||..o{ kontrol_listesi_cevaplari : "fk_kc_3"
    organizasyonlar ||..o{ kullanilan_malzemeler : "fk_mal_1"
    kullanicilar ||..o{ kullanilan_malzemeler : "fk_mal_2"
    gorevler ||..o{ kullanilan_malzemeler : "fk_mal_3"
    organizasyonlar ||..o{ saha_notlari : "fk_not_1"
    kullanicilar ||..o{ saha_notlari : "fk_not_2"
    gorevler ||..o{ saha_notlari : "fk_not_3"
    organizasyonlar ||..o{ saha_fotograflari : "fk_fot_1"
    kullanicilar ||..o{ saha_fotograflari : "fk_fot_2"
    gorevler ||..o{ saha_fotograflari : "fk_fot_3"
    organizasyonlar ||..o{ musteri_imzalari : "fk_imz_1"
    kullanicilar ||..o{ musteri_imzalari : "fk_imz_2"
    gorevler ||..o{ musteri_imzalari : "fk_imz_3"
    bakim_formlari |o..o{ musteri_imzalari : "fk_imz_4"
    ariza_mudahale_formlari |o..o{ musteri_imzalari : "fk_imz_5"
    kullanicilar ||..o{ onay_islemleri : "fk_ony_1"
    kullanicilar |o..o{ onay_islemleri : "fk_ony_2"
    organizasyonlar ||..o{ onay_islemleri : "fk_ony_3"
    gorevler ||..o{ onay_islemleri : "fk_ony_4"
    bakim_formlari |o..o{ onay_islemleri : "fk_ony_5"
    ariza_mudahale_formlari |o..o{ onay_islemleri : "fk_ony_6"
    organizasyonlar ||..o{ bildirimler : "fk_bil_1"
    kullanicilar ||..o{ bildirimler : "fk_bil_2"
    gorevler |o..o{ bildirimler : "fk_bil_3"
    organizasyonlar ||..o{ bildirim_tercihleri : "fk_bt_1"
    kullanicilar ||..o| bildirim_tercihleri : "fk_bt_2"
    organizasyonlar ||..o{ entegrasyon_kuyrugu : "fk_ek_1"
    kullanicilar |o..o{ entegrasyon_kuyrugu : "fk_ek_2"
    gorevler |o..o{ entegrasyon_kuyrugu : "fk_ek_3"
    entegrasyon_kuyrugu |o..o{ entegrasyon_kayitlari : "fk_el_1"
    organizasyonlar ||..o{ entegrasyon_kayitlari : "fk_el_2"
    organizasyonlar {
        bigint id PK
        bigint crm_organizasyon_id UK "nullable"
        varchar firma_adi
        boolean aktif_mi
        varchar zaman_dilimi
        timestamptz son_senkronizasyon_tarihi
        timestamptz olusturulma_tarihi
        timestamptz guncellenme_tarihi
    }
    kullanicilar {
        bigint id PK
        bigint organizasyon_id FK
        bigint crm_kullanici_id "nullable"
        varchar ad
        varchar soyad
        varchar eposta
        varchar parola_hash
        varchar unvan
        varchar telefon
        varchar profil_fotografi_referansi
        boolean aktif_mi
        boolean mobil_erisim_aktif_mi
        bigint crm_oturum_surumu
        timestamptz son_giris_tarihi
        timestamptz son_senkronizasyon_tarihi
        timestamptz olusturulma_tarihi
        timestamptz guncellenme_tarihi
    }
    roller {
        bigint id PK
        varchar rol_kodu UK
        varchar rol_adi
        text aciklama
    }
    kullanici_rolleri {
        bigint organizasyon_id PK,FK
        bigint kullanici_id PK,FK
        bigint rol_id PK,FK
        timestamptz atanma_tarihi
    }
    mobil_oturumlar {
        uuid id PK
        bigint organizasyon_id FK
        bigint kullanici_id FK
        bigint cihaz_id FK
        varchar refresh_token_hash UK
        timestamptz olusturulma_tarihi
        timestamptz son_etkinlik_tarihi
        timestamptz sona_erme_tarihi
        timestamptz iptal_tarihi
        varchar iptal_nedeni
    }
    mobil_cihazlar {
        bigint id PK
        bigint organizasyon_id FK
        bigint kullanici_id FK
        varchar cihaz_kimligi
        varchar cihaz_adi
        varchar platform
        varchar isletim_sistemi_surumu
        varchar uygulama_surumu
        bytea bildirim_tokeni
        boolean aktif_mi
        timestamptz son_etkinlik_tarihi
        timestamptz olusturulma_tarihi
    }
    gorevler {
        bigint id PK
        bigint organizasyon_id FK
        bigint crm_gorev_id "nullable (V5)"
        bigint crm_musteri_id
        bigint crm_asansor_id
        bigint crm_bakim_id
        bigint crm_destek_id
        bigint atanan_kullanici_id FK
        varchar gorev_no
        varchar baslik
        text aciklama
        varchar gorev_turu
        varchar oncelik
        varchar crm_durumu
        varchar mobil_durumu
        bigint crm_version
        timestamptz planlanan_baslangic
        timestamptz son_tarih
        timestamptz baslama_tarihi
        bigint birikmis_sure_ms "V8 nullable"
        timestamptz aktif_baslangic "V8 nullable"
        timestamptz bitis_tarihi
        timestamptz son_senkronizasyon_tarihi
        timestamptz olusturulma_tarihi
        timestamptz guncellenme_tarihi
    }
    gorev_islem_gecmisi {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint kullanici_id FK
        varchar islem_turu
        varchar onceki_durum
        varchar yeni_durum
        text aciklama
        timestamptz islem_tarihi
        bigint crm_islem_referansi
    }
    bakim_formlari {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint kullanici_id FK
        bigint crm_bakim_id "nullable (V4)"
        bigint taslak_kilit_surumu
        jsonb mobil_taslak
        varchar bakim_turu
        timestamptz baslangic_tarihi
        timestamptz bitis_tarihi
        integer gerceklesen_sure_dakika
        text yapilan_islemler
        text tespit_edilen_sorunlar
        text sonuc
        varchar form_durumu
        bigint crm_version
        integer form_surumu
        timestamptz olusturulma_tarihi
        timestamptz guncellenme_tarihi
    }
    ariza_mudahale_formlari {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint kullanici_id FK
        bigint crm_destek_id "nullable (V5)"
        bigint taslak_kilit_surumu
        jsonb mobil_taslak
        text ariza_tanimi
        text ariza_nedeni
        text yapilan_mudahale
        text cozum_aciklamasi
        timestamptz baslangic_tarihi
        timestamptz bitis_tarihi
        varchar cozum_durumu
        varchar form_durumu
        bigint crm_version
        integer form_surumu
        timestamptz olusturulma_tarihi
        timestamptz guncellenme_tarihi
    }
    kontrol_listeleri {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        varchar baslik
        text aciklama
        varchar liste_turu
        integer sablon_surumu
        timestamptz olusturulma_tarihi
    }
    kontrol_listesi_maddeleri {
        bigint id PK
        bigint organizasyon_id FK
        bigint kontrol_listesi_id FK
        bigint crm_kontrol_id
        varchar baslik
        text aciklama
        boolean zorunlu_mu
        boolean uygulanamaz_izinli
        boolean guvenlik_kontrolu "true, false veya NULL"
        varchar cevap_turu
        integer sira_no
    }
    kontrol_listesi_cevaplari {
        bigint id PK
        bigint organizasyon_id FK
        bigint kontrol_maddesi_id FK
        bigint kullanici_id FK
        jsonb cevap
        jsonb bakim_ayrintilari
        text aciklama
        timestamptz tamamlanma_tarihi
        timestamptz guncellenme_tarihi
    }
    kullanilan_malzemeler {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint kullanici_id FK
        varchar malzeme_adi
        numeric miktar
        varchar birim
        numeric birim_maliyet
        text aciklama
        timestamptz kullanim_tarihi
    }
    saha_notlari {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint kullanici_id FK
        text not_metni
        timestamptz olusturulma_tarihi
        timestamptz guncellenme_tarihi
    }
    saha_fotograflari {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint kullanici_id FK
        varchar fotograf_kategorisi
        varchar dosya_adi
        varchar mime_type
        bigint dosya_boyutu
        varchar depolama_referansi
        varchar dosya_checksum
        bigint crm_dosya_id
        varchar aktarim_durumu
        timestamptz cekilme_tarihi
        timestamptz yuklenme_tarihi
        varchar crm_dosya_kaynagi
    }
    musteri_imzalari {
        text durum
        bigint rapor_id FK
        bigint rapor_surumu
        varchar rapor_ozeti
        jsonb rapor_kopyasi
        bigint kayit_surumu
        jsonb bilgiler
        text beyan
        text beyan_surumu
        timestamptz girisim_zamani
        timestamptz teslim_zamani
        text gecersiz_nedeni
        timestamptz gecersiz_zamani
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint kullanici_id FK
        varchar imzalayan_adi
        varchar imza_depolama_referansi
        varchar imza_checksum
        integer onaylanan_form_surumu
        timestamptz imza_tarihi
        varchar aktarim_durumu
        timestamptz olusturulma_tarihi
        integer bakim_form_surumu FK
        integer ariza_form_surumu FK
    }
    onay_islemleri {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint gonderen_kullanici_id FK
        bigint degerlendiren_kullanici_id FK
        integer form_surumu
        varchar onay_durumu
        text degerlendirme_aciklamasi
        bigint crm_onay_referansi
        timestamptz gonderilme_tarihi
        timestamptz degerlendirme_tarihi
        integer bakim_form_surumu FK
        integer ariza_form_surumu FK
        jsonb gonderim_icerigi
    }
    bildirimler {
        bigint id PK
        bigint organizasyon_id FK
        bigint kullanici_id FK
        bigint gorev_id FK
        varchar bildirim_turu
        varchar baslik
        text mesaj
        uuid olay_kimligi
        boolean okundu_mu
        timestamptz olusturulma_tarihi
        timestamptz okunma_tarihi
    }
    bildirim_tercihleri {
        bigint id PK
        bigint organizasyon_id FK
        bigint kullanici_id FK
        boolean gorev_bildirimleri
        boolean bakim_hatirlatmalari
        boolean ariza_bildirimleri
        boolean onay_bildirimleri
        boolean push_bildirimleri
        timestamptz guncellenme_tarihi
    }
    entegrasyon_kuyrugu {
        bigint id PK
        bigint organizasyon_id FK
        bigint gorev_id FK
        bigint kullanici_id FK
        uuid komut_kimligi UK
        uuid korelasyon_kimligi
        varchar islem_turu
        varchar hedef_kaynak_turu
        bigint hedef_crm_id
        bigint beklenen_crm_version
        jsonb payload
        varchar durum
        integer deneme_sayisi
        timestamptz sonraki_deneme_tarihi
        varchar son_hata_kodu
        timestamptz olusturulma_tarihi
        timestamptz tamamlanma_tarihi
        uuid kiralama_kimligi
        timestamptz kiralama_bitis_tarihi
    }
    entegrasyon_kayitlari {
        bigint id PK
        bigint organizasyon_id FK
        bigint kuyruk_id FK
        uuid korelasyon_kimligi FK
        varchar islem_turu
        varchar aktarim_yonu
        varchar sonuc
        integer http_durum_kodu
        varchar hata_kodu
        text hata_aciklamasi
        integer islem_suresi_ms
        timestamptz islem_tarihi
    }
```

## V6 ve V7 görev ilişkileri

```mermaid
erDiagram
 gorevler ||--o{ saha_fotograflari : fotograf
 gorevler ||--o{ saha_belgeleri : belge
 kontrol_listesi_maddeleri o|--o{ saha_fotograflari : kanit
 kontrol_listesi_maddeleri o|--o{ saha_belgeleri : belge
 gorevler ||--o| gorev_malzeme_durumu : surum
 gorevler ||--o{ malzeme_gecmisi : istek
 organizasyonlar ||--o{ malzeme_katalogu : katalog
 gorevler ||--o{ kullanilan_malzemeler : kullanim
 malzeme_katalogu o|--o{ kullanilan_malzemeler : urun
 kullanilan_malzemeler ||--o| parca_degisimleri : degisim
 kullanilan_malzemeler ||--o{ parca_serileri : seri
 parca_degisimleri ||--o{ parca_fotograflari : taraf
 saha_fotograflari ||--o{ parca_fotograflari : dosya
 gorevler ||--o{ malzeme_ihtiyaclari : ihtiyac
 malzeme_katalogu ||--o{ malzeme_ihtiyaclari : urun
```
