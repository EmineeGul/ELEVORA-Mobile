# Veritabanı ilişkileri

Her tabloda bir PK vardır. `kullanici_rolleri` bileşik PK kullanır, `mobil_oturumlar` UUID PK kullanır, diğer PK’ler BIGINT identity’dir. Tenant alt kayıtlarının organizasyon FK’si ve iş ilişkilerinde bileşik FK’si bulunur. Tüm fiziksel FK’ler **ON DELETE RESTRICT**, **ON UPDATE RESTRICT**, **MATCH SIMPLE** kullanır. Üst anahtar değerleri değişmez. İmha gereken durumda açık politika ve bağımlılık sırası uygulanır. Opsiyonel bağlantıda referans bileşeni NULL ise FK aranmaz, şirket FK’si korunur.

## Fiziksel foreign key kataloğu

| FK | Alt tablo ve sütunları | Üst tablo ve hedef anahtarı | Alt başına üst | Üst başına alt |
| --- | --- | --- | --- | --- |
| `fk_kul_1` | `kullanicilar(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_kr_1` | `kullanici_rolleri(rol_id)` | `roller(id)` | 1 | 0..N |
| `fk_kr_2` | `kullanici_rolleri(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_kr_3` | `kullanici_rolleri(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..1 |
| `fk_ot_1` | `mobil_oturumlar(organizasyon_id,kullanici_id,cihaz_id)` | `mobil_cihazlar(organizasyon_id,kullanici_id,id)` | 1 | 0..N |
| `fk_ot_2` | `mobil_oturumlar(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_ot_3` | `mobil_oturumlar(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_cih_1` | `mobil_cihazlar(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_cih_2` | `mobil_cihazlar(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_gor_1` | `gorevler(organizasyon_id,atanan_kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 0..1 | 0..N |
| `fk_gor_2` | `gorevler(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_gis_1` | `gorev_islem_gecmisi(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_gis_2` | `gorev_islem_gecmisi(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 0..1 | 0..N |
| `fk_gis_3` | `gorev_islem_gecmisi(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_bak_1` | `bakim_formlari(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_bak_2` | `bakim_formlari(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_bak_3` | `bakim_formlari(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_arz_1` | `ariza_mudahale_formlari(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_arz_2` | `ariza_mudahale_formlari(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_arz_3` | `ariza_mudahale_formlari(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_kl_1` | `kontrol_listeleri(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_kl_2` | `kontrol_listeleri(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_km_1` | `kontrol_listesi_maddeleri(organizasyon_id,kontrol_listesi_id)` | `kontrol_listeleri(organizasyon_id,id)` | 1 | 0..N |
| `fk_km_2` | `kontrol_listesi_maddeleri(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_kc_1` | `kontrol_listesi_cevaplari(organizasyon_id,kontrol_maddesi_id)` | `kontrol_listesi_maddeleri(organizasyon_id,id)` | 1 | 0..1 |
| `fk_kc_2` | `kontrol_listesi_cevaplari(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_kc_3` | `kontrol_listesi_cevaplari(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_mal_1` | `kullanilan_malzemeler(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_mal_2` | `kullanilan_malzemeler(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_mal_3` | `kullanilan_malzemeler(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_not_1` | `saha_notlari(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_not_2` | `saha_notlari(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_not_3` | `saha_notlari(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_fot_1` | `saha_fotograflari(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_fot_2` | `saha_fotograflari(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_fot_3` | `saha_fotograflari(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_imz_1` | `musteri_imzalari(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_imz_2` | `musteri_imzalari(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_imz_3` | `musteri_imzalari(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_imz_4` | `musteri_imzalari(organizasyon_id,gorev_id,bakim_form_surumu)` | `bakim_formlari(organizasyon_id,gorev_id,form_surumu)` | 0..1 | 0..N |
| `fk_imz_5` | `musteri_imzalari(organizasyon_id,gorev_id,ariza_form_surumu)` | `ariza_mudahale_formlari(organizasyon_id,gorev_id,form_surumu)` | 0..1 | 0..N |
| `fk_ony_1` | `onay_islemleri(organizasyon_id,gonderen_kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_ony_2` | `onay_islemleri(organizasyon_id,degerlendiren_kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 0..1 | 0..N |
| `fk_ony_3` | `onay_islemleri(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_ony_4` | `onay_islemleri(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 1 | 0..N |
| `fk_ony_5` | `onay_islemleri(organizasyon_id,gorev_id,bakim_form_surumu)` | `bakim_formlari(organizasyon_id,gorev_id,form_surumu)` | 0..1 | 0..N |
| `fk_ony_6` | `onay_islemleri(organizasyon_id,gorev_id,ariza_form_surumu)` | `ariza_mudahale_formlari(organizasyon_id,gorev_id,form_surumu)` | 0..1 | 0..N |
| `fk_bil_1` | `bildirimler(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_bil_2` | `bildirimler(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..N |
| `fk_bil_3` | `bildirimler(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 0..1 | 0..N |
| `fk_bt_1` | `bildirim_tercihleri(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_bt_2` | `bildirim_tercihleri(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 1 | 0..1 |
| `fk_ek_1` | `entegrasyon_kuyrugu(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |
| `fk_ek_2` | `entegrasyon_kuyrugu(organizasyon_id,kullanici_id)` | `kullanicilar(organizasyon_id,id)` | 0..1 | 0..N |
| `fk_ek_3` | `entegrasyon_kuyrugu(organizasyon_id,gorev_id)` | `gorevler(organizasyon_id,id)` | 0..1 | 0..N |
| `fk_el_1` | `entegrasyon_kayitlari(organizasyon_id,kuyruk_id,korelasyon_kimligi)` | `entegrasyon_kuyrugu(organizasyon_id,id,korelasyon_kimligi)` | 0..1 | 0..N |
| `fk_el_2` | `entegrasyon_kayitlari(organizasyon_id)` | `organizasyonlar(id)` | 1 | 0..N |

## İş ilişkileri ve geçmiş

- **Rol** Kullanıcı başına UNIQUE en çok bir rol sağlar. Eşleme sırasında 0 rol mümkün, etkin oturum için tam 1 doğrulanmış CRM rol eşlemesi zorunludur. Çoklu rol talebi ayrı karar gerektirir.
- **Atama ve cihaz** Bir görevde 0..1 güncel yerel atama bulunur. Geçmişteki aktör kimlikleri yeniden atamayla değiştirilmez. Oturumun cihaz FK’si tenant yanında cihaz sahibini de doğrular.
- **Bakım ve arıza** Önerilen modelde bir görevde aynı anda tek form ailesi yürütülür ve her ailede 0..N sürüm bulunur. Açılışta CRM hedefini ve aileyi backend doğrular. Görev kilidi altında yeni sürüm numarası ayrılır. Gönderilmiş sürümün içeriği dondurulur. Düzeltmede yeni satır açılır. İmzalanan sürüm içerik değişikliğinden önce dondurulur, sonraki içerik değişikliği yeni sürüm ve yeni imza gerektirir. İmzanın iki tipli FK’sinden tam biri doludur. Genel form dışı operasyon imzası açık karardır.
- **Kontroller** Görev 0..N liste, liste 0..N madde, madde 0..1 güncel cevap taşır. Gönderim transaction’ı görevi kilitler. Zorunlu maddeleri, cevap türünü, güncel yetkiyi, form ailesini ve ilgili eki doğrular. Gönderilen liste/madde tanımları, cevaplar ve ilgili saha notu/malzeme verileri, medya kimlikleriyle birlikte değişmez gönderim görüntüsüne alınır. İlgili düzenlemeler aynı görev kilidini kullanır.
- **Onay** Görevde 0..N gönderim vardır, görev genelinde her gönderimin sıra numarası farklıdır. Form dışı görev onayında iki tipli form FK’si boştur. Formlu gönderimde backend doğru aileyi ve sürümü zorunlu kılar. Bir gönderim kararı CRM’den doğrulanınca kayda işlenir, sonraki CRM karar değişikliği önceki karar ve yenisiyle beraber eklemeli görev geçmişine yazılır. Gönderim verisi korunur. Yeni gönderim revizyonu eski gönderimi değiştirmez. Onay kararının kimliği API sözleşmesine bağlıdır.
- **Aktarım ve dosya** CRM görevi henüz ortaya çıkmamış oluşturma komutu görev bağı olmadan sıraya girebilir. Başarı doğrulamasından sonra görev izdüşümü ve kuyruk bağı aynı yerel transaction’da tamamlanır. Giden aktarım geçmişi komutun tenant ve korelasyon kimliğine bağlıdır. Fotoğraf, bakım ve arıza bağlantısını görevin CRM referanslarından alır. Bağlı operasyon kimliğinin sonradan değişmesi halinde önceki fotoğraflar yeni hedefe taşınmaz. Gönderim sırasında hedef ve medya kimlikleri dondurulur. İlk gönderim öncesi işlem bağının değişmesi durumunda aktarım durdurulur ve uzlaştırılır.
- **CRM dış referansları** `crm_*` iş kimliklerinin yerel FK’si yoktur. Yerel tenant CRM organizasyonuna çözülür. CRM aynı organizasyondaki müşteri–asansör–operasyon zincirini ve gerekirse aktör yetkisini doğrular. [Eşleme](07-crm-data-mapping.md)

## Normalizasyon

Rol sözlüğü, kontrol liste ve maddeleri, kişi-cihaz-oturum, bildirim tercihleri ve kuyruk-deneme ilişkileri bağımsız olgular olarak ayrılmıştır. Bileşik tenant FK’leri için organizasyon kimliğinin alt satırda tekrarlanması güvenlik amaçlıdır. Görevdeki CRM bakım/destek kimliğinin formdaki kopyası tarihsel hedefi dondurur. Kullanıcı ve cihaz kimliğinin oturumda birlikte tutulması sahibin bileşik FK ile doğrulanmasını sağlar. `gerceklesen_sure_dakika` süre anlarından türetilir. `okundu_mu` ve imzanın sürüm kopyası satır içi CHECK ile tutarlı tutulur. Anlık görüntüde kopyalanan saha verisi denetim içindir. Bu tekrarlar bilinçli 3NF istisnalarıdır. Rol ve sürüm alternatifleri [açık kararlardadır](10-open-design-decisions.md).
