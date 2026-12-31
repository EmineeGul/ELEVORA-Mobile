# PDD-003 – ELEVORA Mobile Veritabanı Tasarımı ve CRM Entegrasyon Mimarisi

## 1. Projenin mevcut durumu

ELEVORA Mobile projesinde katmanlı mimari oluşturulmuş ve gereksinim analizi tamamlanmıştır.

PDD-001 kapsamında frontend ve backend klasör yapıları hazırlanmıştır.

PDD-002 kapsamında 65 fonksiyonel, 21 fonksiyonel olmayan, 14 veri gereksinimi ve 15 iş kuralı olmak üzere toplam 115 gereksinim tanımlanmıştır.

Bu aşamada mevcut gereksinimlere uygun ilişkisel veritabanı tasarımını oluşturacağız.

Mevcut gereksinim dokümanlarını ve AGENTS.md dosyasını çalışmaya başlamadan önce oku.

## 2. Mimari kararlarımız

Mevcut ELEVORA CRM web uygulamasının kaynak kodu ve fiziksel PostgreSQL şeması üzerinde yapay zekâ destekli teknik inceleme gerçekleştirdik. Bu incelemenin sonuçlarını değerlendirerek aşağıdaki mimari kararları belirledik:

- ELEVORA CRM ve ELEVORA Mobile ayrı projeler olacaktır.
- CRM frontend uygulaması React kullanacaktır.
- Mobil frontend uygulaması Flutter kullanacaktır.
- Her iki uygulamanın ayrı Spring Boot backend'i olacaktır.
- Her iki uygulamanın ayrı PostgreSQL veritabanı olacaktır.
- Backend uygulamaları REST API üzerinden haberleşecektir.
- Mobile Backend doğrudan CRM veritabanına bağlanmayacaktır.
- CRM Backend doğrudan mobil veritabanına bağlanmayacaktır.
- İki veritabanı arasında fiziksel foreign key oluşturulmayacaktır.
- Mobil uygulama CRM web uygulamasının birebir kopyası olmayacaktır.
- Mobil uygulama saha operasyonlarına yönelik bağımsız veri modeline sahip olacaktır.
- Ortak iş süreçlerinde veri tutarlılığı sağlanacaktır.
- Mobil uygulama şirket yöneticisi ve saha personeli olmak üzere iki temel kullanıcı rolüne sahip olacaktır.

## 3. Mevcut CRM veritabanından elde ettiğimiz teknik bilgiler

İncelenen CRM veritabanının özellikleri:

- Veritabanı adı: crm_system_db
- PostgreSQL sürümü: 17.9
- Port: 5432
- Şema: public
- Fiziksel tablo sayısı: 59
- View sayısı: 6
- Index sayısı: 161

Mobil entegrasyon açısından önemli CRM tabloları:

- organizasyonlar
- kullanicilar
- roller
- yetkiler
- kullanici_rolleri
- rol_yetkileri
- musteriler
- asansorler
- asansor_fotograflari
- bakimlar
- gorevler
- gorev_numaralari
- gorev_kontrolleri
- gorev_islemleri
- gorev_dosyalari
- destek_talepleri
- destek_islemleri
- destek_fotograflari
- company_web_sessions

CRM kayıtlarının temel kimlik alanları BIGINT türündedir.

CRM kayıtlarına mobil taraftan referans verilirken kayıt kimliği ile organizasyon kimliği birlikte kullanılacaktır.

CRM fiziksel şemasında organizasyon bazlı bileşik foreign key kısıtlamaları bulunmaktadır. Ancak Row-Level Security politikaları etkin değildir.

Mobil sistemde şirket izolasyonu hem backend yetkilendirmesi hem de veritabanı ilişkileri üzerinden sağlanmalıdır.

Bu bilgiler mevcut teknik inceleme raporuna dayanmaktadır. Canlı HTTP davranışlarının doğrulandığı varsayılmamalıdır.

## 4. CRM kullanıcı yapısı ve mobil kimlik yönetimi

CRM tarafında kullanıcılar ve personeller kullanicilar tablosunda tutulmaktadır.

Entegrasyon açısından önemli alanlar:

- id
- organizasyon_id
- ad
- soyad
- eposta
- aktif_mi
- access_type
- mobile_enabled
- saha_teknisyeni
- must_change_password
- parola_oturum_surumu

Mevcut access_type değerleri WEB, MOBILE ve NONE şeklindedir.

Şirket yöneticilerinin mevcut hesapları WEB erişimine sahiptir. Saha personellerinin mobil erişim altyapısı bulunmaktadır.

Ancak mevcut CRM kimlik doğrulama yapısı her iki kullanıcı türünün mobil girişini eksiksiz desteklememektedir.

Bu nedenle:

- CRM kullanıcı kimliği ana kimlik kaynağı olacaktır.
- Mobil kullanıcı kayıtları CRM kimlikleriyle eşleştirilecektir.
- CRM parola hashleri mobil veritabanına kopyalanmayacaktır.
- Mobil oturumlar Mobile Backend tarafından yönetilecektir.
- CRM hesabının pasifleştirilmesi veya erişim yetkisinin kaldırılması mobil erişime yansıtılmalıdır.
- Şirket yöneticisi ve saha personeli mobil uygulamaya giriş yapabilmelidir.
- Mevcut CRM erişim kısıtlamalarını aşan geçici veya güvensiz giriş yöntemleri tasarlanmamalıdır.
- CRM tarafında gerekli kimlik doğrulama geliştirmeleri entegrasyon gereksinimi olarak belgelenmelidir.

Kimlik doğrulama protokolünün ayrıntılı uygulaması sonraki PDD aşamasında gerçekleştirilecektir.

## 5. Veri sahipliği

Ortak iş verilerinin iki farklı sistem tarafından bağımsız olarak değiştirilmesini istemiyoruz.

### CRM tarafından yönetilecek ana veriler

- Şirketler
- Kullanıcı kimlikleri
- Kullanıcıların temel erişim yetkileri
- Müşteriler
- Asansörler
- Görev atamaları
- Bakım planları
- Arıza ve destek talepleri
- CRM tarafından kabul edilmiş görev sonuçları
- Nihai iş durumları
- Yönetici onay kararları

### Mobile Backend tarafından yönetilecek veriler

- Mobil kullanıcı profili ve kimlik eşlemeleri
- Mobil cihaz kayıtları
- Mobil oturumlar
- Mobil çalışma kayıtları
- Saha işlem taslakları
- Bakım formu taslakları
- Arıza müdahale formu taslakları
- Kontrol listesi cevapları
- Kullanılan malzeme kayıtları
- Saha notları
- Fotoğraf yükleme kayıtları
- Müşteri imza kayıtları
- Mobil bildirimler
- Bildirim tercihleri
- Entegrasyon kuyruğu
- Entegrasyon işlem geçmişi

Mobil uygulamadan gönderilen iş sonuçları CRM tarafından kabul edildiğinde ilgili CRM kaydına yansıtılacaktır.

Mobil çalışma durumları ile CRM tarafından kabul edilen nihai iş durumları birbirinden ayrılmalıdır.

Müşteri ve asansör verileri için bağımsız ana veri yönetimi oluşturulmayacaktır. Gerektiğinde mobil çalışma kayıtlarında CRM kimlikleri ve minimum görüntüleme bilgileri tutulabilir.

## 6. Mobil veritabanı tabloları

Mobil veritabanımız için aşağıdaki 22 tabloyu tasarımın başlangıç modeli olarak belirledik.

Bu tabloların tamamını mevcut 115 gereksinimle karşılaştırarak değerlendir. Her tablonun gerçek bir işlevi bulunmalıdır.

Gereksiz veri tekrarı veya normalizasyon problemi tespit edersen gerekçesiyle raporla. Bizim onayımız olmadan tablo çıkarma, birleştirme veya yeni tablo ekleme kararı verme.

### 6.1. Organizasyonlar

Tablo adı: organizasyonlar

Amaç: CRM şirketlerinin mobil sistemdeki referans kayıtlarını tutmak.

Temel alanlar:

- id
- crm_organizasyon_id
- firma_adi
- aktif_mi
- zaman_dilimi
- son_senkronizasyon_tarihi
- olusturulma_tarihi
- guncellenme_tarihi

crm_organizasyon_id benzersiz olmalıdır.

Şirketin ana yönetimi CRM tarafında kalacaktır.

### 6.2. Kullanıcılar

Tablo adı: kullanicilar

Amaç: Mobil kullanıcı profillerini ve CRM kullanıcı kimliği eşlemelerini tutmak.

Temel alanlar:

- id
- organizasyon_id
- crm_kullanici_id
- ad
- soyad
- eposta
- telefon
- profil_fotografi_referansi
- aktif_mi
- mobil_erisim_aktif_mi
- crm_oturum_surumu
- son_giris_tarihi
- son_senkronizasyon_tarihi
- olusturulma_tarihi
- guncellenme_tarihi

Parola veya CRM parola hash alanı bulunmayacaktır.

Organizasyon ve CRM kullanıcı kimliği birlikte benzersiz olmalıdır.

### 6.3. Roller

Tablo adı: roller

Amaç: Mobil uygulamanın temel rol tanımlarını tutmak.

Temel alanlar:

- id
- rol_kodu
- rol_adi
- aciklama

Başlangıç rol kodları:

- COMPANY_ADMIN
- FIELD_PERSONNEL

rol_kodu benzersiz olmalıdır.

Bu roller CRM yetkilendirme kaynağından bağımsız olarak kullanıcıya daha fazla yetki kazandırmamalıdır.

### 6.4. Kullanıcı rolleri

Tablo adı: kullanici_rolleri

Amaç: Mobil kullanıcı ve rol ilişkisini tutmak.

Temel alanlar:

- organizasyon_id
- kullanici_id
- rol_id
- atanma_tarihi

Kullanıcı ve rol kombinasyonu benzersiz olmalıdır.

Mevcut iki rollü sistemde bu tablonun gerekliliğini ve tek rol kısıtının nasıl uygulanabileceğini ayrıca değerlendir.

### 6.5. Mobil oturumlar

Tablo adı: mobil_oturumlar

Amaç: Mobil kullanıcı oturumlarını ve oturum iptallerini yönetmek.

Temel alanlar:

- id
- organizasyon_id
- kullanici_id
- cihaz_id
- refresh_token_hash
- olusturulma_tarihi
- son_etkinlik_tarihi
- sona_erme_tarihi
- iptal_tarihi
- iptal_nedeni

Oturum kimliği UUID olarak tasarlanmalıdır.

Refresh token açık metin olarak saklanmamalıdır.

### 6.6. Mobil cihazlar

Tablo adı: mobil_cihazlar

Amaç: Mobil uygulamaya giriş yapan cihazları yönetmek.

Temel alanlar:

- id
- organizasyon_id
- kullanici_id
- cihaz_kimligi
- cihaz_adi
- platform
- isletim_sistemi_surumu
- uygulama_surumu
- bildirim_tokeni
- aktif_mi
- son_etkinlik_tarihi
- olusturulma_tarihi

Platform değerleri ANDROID ve IOS olarak tasarlanmalıdır.

Bildirim tokenları hassas veri olarak değerlendirilmelidir.

### 6.7. Görevler

Tablo adı: gorevler

Amaç: CRM görevlerinin mobil çalışma kayıtlarını tutmak.

Temel alanlar:

- id
- organizasyon_id
- crm_gorev_id
- crm_musteri_id
- crm_asansor_id
- crm_bakim_id
- crm_destek_id
- atanan_kullanici_id
- gorev_no
- baslik
- aciklama
- gorev_turu
- oncelik
- crm_durumu
- mobil_durumu
- crm_version
- planlanan_baslangic
- son_tarih
- baslama_tarihi
- bitis_tarihi
- son_senkronizasyon_tarihi
- olusturulma_tarihi
- guncellenme_tarihi

Organizasyon ve CRM görev kimliği birlikte benzersiz olmalıdır.

CRM referans alanları için mobil veritabanında harici foreign key tanımlanmamalıdır.

### 6.8. Görev işlem geçmişi

Tablo adı: gorev_islem_gecmisi

Amaç: Mobil görevlerde gerçekleştirilen işlemlerin geçmişini tutmak.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- kullanici_id
- islem_turu
- onceki_durum
- yeni_durum
- aciklama
- islem_tarihi
- crm_islem_referansi

İşlem geçmişi normal kullanıcılar tarafından değiştirilememeli veya silinememelidir.

### 6.9. Bakım formları

Tablo adı: bakim_formlari

Amaç: Saha personelinin bakım sırasında oluşturduğu çalışma formlarını tutmak.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- kullanici_id
- crm_bakim_id
- bakim_turu
- baslangic_tarihi
- bitis_tarihi
- gerceklesen_sure_dakika
- yapilan_islemler
- tespit_edilen_sorunlar
- sonuc
- form_durumu
- crm_version
- form_surumu
- olusturulma_tarihi
- guncellenme_tarihi

Bakım formunun düzeltmeye gönderilmesi durumunda önceki gönderimin izlenebilirliği korunmalıdır.

### 6.10. Arıza müdahale formları

Tablo adı: ariza_mudahale_formlari

Amaç: Arıza müdahalesi sırasında gerçekleştirilen işlemleri kaydetmek.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- kullanici_id
- crm_destek_id
- ariza_tanimi
- ariza_nedeni
- yapilan_mudahale
- cozum_aciklamasi
- baslangic_tarihi
- bitis_tarihi
- cozum_durumu
- form_durumu
- crm_version
- form_surumu
- olusturulma_tarihi
- guncellenme_tarihi

### 6.11. Kontrol listeleri

Tablo adı: kontrol_listeleri

Amaç: Görevlere bağlı kontrol listelerini tutmak.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- baslik
- aciklama
- liste_turu
- sablon_surumu
- olusturulma_tarihi

### 6.12. Kontrol listesi maddeleri

Tablo adı: kontrol_listesi_maddeleri

Amaç: Kontrol listelerindeki ayrı kontrol maddelerini tutmak.

Temel alanlar:

- id
- organizasyon_id
- kontrol_listesi_id
- crm_kontrol_id
- baslik
- aciklama
- zorunlu_mu
- cevap_turu
- sira_no

CRM kontrol kimliği yalnızca CRM'den alınmış maddeler için kullanılacaktır.

### 6.13. Kontrol listesi cevapları

Tablo adı: kontrol_listesi_cevaplari

Amaç: Saha personelinin kontrol maddelerine verdiği cevapları tutmak.

Temel alanlar:

- id
- organizasyon_id
- kontrol_maddesi_id
- kullanici_id
- cevap
- aciklama
- tamamlanma_tarihi
- guncellenme_tarihi

Zorunlu maddeler tamamlanmadan ilgili saha işlemi onaya gönderilememelidir.

### 6.14. Kullanılan malzemeler

Tablo adı: kullanilan_malzemeler

Amaç: Bakım ve arıza müdahalesinde kullanılan malzemeleri kaydetmek.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- kullanici_id
- malzeme_adi
- miktar
- birim
- birim_maliyet
- aciklama
- kullanim_tarihi

Miktar sıfırdan büyük olmalıdır.

Maliyet alanı negatif olamaz.

Mobil uygulama bağımsız stok yönetim sistemi olarak tasarlanmamalıdır.

### 6.15. Saha notları

Tablo adı: saha_notlari

Amaç: Saha personelinin görev sırasında eklediği notları tutmak.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- kullanici_id
- not_metni
- olusturulma_tarihi
- guncellenme_tarihi

Boş not oluşturulmasına izin verilmemelidir.

### 6.16. Saha fotoğrafları

Tablo adı: saha_fotograflari

Amaç: Bakım ve arıza işlemlerine ilişkin fotoğrafların metadata ve aktarım bilgilerini tutmak.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- kullanici_id
- fotoğraf_kategorisi
- dosya_adi
- mime_type
- dosya_boyutu
- depolama_referansi
- dosya_checksum
- crm_dosya_id
- aktarim_durumu
- cekilme_tarihi
- yuklenme_tarihi

Fiziksel sütun isimlerinde Türkçe karakter kullanılmamalıdır.

Fotoğraf kategorileri:

- ONCESI
- SONRASI
- ARIZA
- BAKIM
- DIGER

Fotoğraf dosyalarının depolama yöntemi sonraki uygulama aşamasında kesinleştirilecektir.

CRM entegrasyonunda mevcut JPEG/PNG ve 5 MiB sınırları dikkate alınmalıdır.

Dosya erişimi şirket ve görev yetkisine göre korunmalıdır.

### 6.17. Müşteri imzaları

Tablo adı: musteri_imzalari

Amaç: Saha işlemi sonucunda alınan müşteri teslim imzasını ilgili iş kaydıyla ilişkilendirmek.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- kullanici_id
- imzalayan_adi
- imza_depolama_referansi
- imza_checksum
- onaylanan_form_surumu
- imza_tarihi
- aktarim_durumu
- olusturulma_tarihi

İmza ilgili form sürümüne bağlanmalıdır.

İmza verisi kişisel veri olarak korunmalıdır.

Bu özellik nitelikli elektronik imza olarak tanımlanmamalıdır.

### 6.18. Onay işlemleri

Tablo adı: onay_islemleri

Amaç: Görevlerin onaya gönderilmesi, onaylanması ve düzeltmeye iade edilmesi süreçlerini takip etmek.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- gonderen_kullanici_id
- degerlendiren_kullanici_id
- form_surumu
- onay_durumu
- degerlendirme_aciklamasi
- crm_onay_referansi
- gonderilme_tarihi
- degerlendirme_tarihi

Onay işlemleri geçmiş kayıtları korunarak tasarlanmalıdır.

CRM tarafından kabul edilmeyen mobil onay işlemleri nihai onay olarak gösterilmemelidir.

### 6.19. Bildirimler

Tablo adı: bildirimler

Amaç: Mobil kullanıcılara ait bildirimleri tutmak.

Temel alanlar:

- id
- organizasyon_id
- kullanici_id
- gorev_id
- bildirim_turu
- baslik
- mesaj
- olay_kimligi
- okundu_mu
- olusturulma_tarihi
- okunma_tarihi

Görev ataması, görev değişikliği, yaklaşan bakım, onay sonucu ve düzeltme talebi bildirimleri desteklenebilmelidir.

### 6.20. Bildirim tercihleri

Tablo adı: bildirim_tercihleri

Amaç: Kullanıcıların mobil bildirim tercihlerini tutmak.

Temel alanlar:

- id
- organizasyon_id
- kullanici_id
- gorev_bildirimleri
- bakim_hatirlatmalari
- ariza_bildirimleri
- onay_bildirimleri
- push_bildirimleri
- guncellenme_tarihi

Her kullanıcı için en fazla bir bildirim tercih kaydı bulunmalıdır.

### 6.21. Entegrasyon kuyruğu

Tablo adı: entegrasyon_kuyrugu

Amaç: CRM Backend'e gönderilecek işlemleri güvenli ve tekrar kontrollü şekilde takip etmek.

Temel alanlar:

- id
- organizasyon_id
- gorev_id
- kullanici_id
- komut_kimligi
- korelasyon_kimligi
- islem_turu
- hedef_kaynak_turu
- hedef_crm_id
- beklenen_crm_version
- payload
- durum
- deneme_sayisi
- sonraki_deneme_tarihi
- son_hata_kodu
- olusturulma_tarihi
- tamamlanma_tarihi

komut_kimligi benzersiz olmalıdır.

Payload alanı gerekli durumlarda JSONB olarak tasarlanabilir.

Parola, erişim tokenı, imza veya fotoğrafın ham içeriği entegrasyon payload geçmişinde tutulmamalıdır.

Entegrasyon kuyruğu tam çevrimdışı çalışma özelliğinin kesinleştiği anlamına gelmemektedir.

### 6.22. Entegrasyon kayıtları

Tablo adı: entegrasyon_kayitlari

Amaç: İki backend arasındaki veri aktarım işlemlerinin geçmişini tutmak.

Temel alanlar:

- id
- organizasyon_id
- kuyruk_id
- korelasyon_kimligi
- islem_turu
- aktarim_yonu
- sonuc
- http_durum_kodu
- hata_kodu
- hata_aciklamasi
- islem_suresi_ms
- islem_tarihi

Entegrasyon kayıtlarında hassas HTTP başlıkları, tokenlar, parolalar veya gereksiz kişisel veriler saklanmamalıdır.

## 7. Veri tipi ve isimlendirme standartları

Veritabanı tasarımında aşağıdaki standartları uygula:

- PostgreSQL 17 ile uyumlu tasarım.
- Tablo ve sütun isimleri snake_case biçiminde.
- Fiziksel isimlerde Türkçe karakter kullanılmaması.
- Yerel sayısal primary key alanlarında BIGINT.
- Sayısal primary key üretiminde identity yaklaşımı.
- CRM referans kimliklerinde BIGINT.
- Oturum, komut ve korelasyon kimliklerinde UUID.
- Zaman bilgileri için TIMESTAMPTZ.
- Yalnızca tarih gerektiren alanlarda DATE.
- Mantıksal alanlarda BOOLEAN.
- Parasal değerlerde NUMERIC(12,2).
- Malzeme miktarlarında NUMERIC(12,3).
- Uzun açıklamalarda TEXT.
- Sınırlı metinlerde uygun uzunlukta VARCHAR.
- Esnek entegrasyon verilerinde gerektiğinde JSONB.

Her sütun için kesin veri tipi, uzunluk, nullable durumu ve varsayılan değer belirle.

Önerilen temel alanlarda değişiklik gerekirse gerekçesini raporla.

## 8. İlişkisel veritabanı kuralları

Tasarım mümkün olduğunca üçüncü normal forma uygun olmalıdır.

Aşağıdaki ilişkileri temel al:

- Bir organizasyonun birden fazla kullanıcısı olabilir.
- Bir kullanıcının rol ilişkisi bulunur.
- Bir kullanıcının birden fazla cihazı olabilir.
- Bir cihazın birden fazla oturumu olabilir.
- Bir organizasyonun birden fazla mobil görev kaydı olabilir.
- Bir saha personeline birden fazla görev atanabilir.
- Bir görevin birden fazla işlem geçmişi kaydı olabilir.
- Bir görevin bakım veya arıza müdahale formu bulunabilir.
- Bir görevin birden fazla kontrol listesi olabilir.
- Bir kontrol listesinin birden fazla maddesi olabilir.
- Bir kontrol maddesine ait cevap kayıtları bulunabilir.
- Bir görevin birden fazla malzeme kaydı olabilir.
- Bir görevin birden fazla saha notu olabilir.
- Bir görevin birden fazla fotoğrafı olabilir.
- Bir görevin farklı form sürümlerine bağlı imza kayıtları olabilir.
- Bir görevin birden fazla onay işlemi olabilir.
- Bir kullanıcının birden fazla bildirimi olabilir.
- Bir kullanıcının en fazla bir bildirim tercih kaydı olabilir.
- Bir görevin birden fazla entegrasyon komutu olabilir.
- Bir entegrasyon komutunun birden fazla işlem geçmişi kaydı olabilir.

Bakım ve arıza formu sürümlerinin, kontrol cevaplarının ve onay kayıtlarının cardinality kurallarını ayrıntılı tasarla.

Tarihsel kayıtların kaybolmasına neden olacak ilişkiler oluşturma.

## 9. Multi-tenant veri izolasyonu

Mobil uygulama birden fazla şirket tarafından kullanılacaktır.

Şirketler birbirlerinin kullanıcılarını, görevlerini, bakım kayıtlarını, arıza kayıtlarını, fotoğraflarını ve diğer verilerini görüntüleyememelidir.

Bu nedenle:

- Şirkete ait iş tablolarında organizasyon_id bulunmalıdır.
- İlişkili tenant tablolarında organizasyon kimliği tutarlılığı sağlanmalıdır.
- Gerektiğinde id ve organizasyon_id bileşik UNIQUE kısıtlamaları kullanılmalıdır.
- Tenant kapsamlı bileşik foreign key ilişkileri tasarlanmalıdır.
- Şirket bazlı sorgular için uygun indexler belirlenmelidir.
- Backend organizasyon kimliğini doğrulanmış kullanıcı bağlamından almalıdır.
- İstemciden gönderilen organizasyon kimliğine tek başına güvenilmemelidir.
- Saha personelinin yalnızca yetkili olduğu ve kendisine atanmış kayıtları görüntülemesi sağlanmalıdır.
- Şirket yöneticisi yalnızca kendi şirketinin kayıtlarına erişebilmelidir.

Row-Level Security kullanımını ayrıca değerlendir ancak bu aşamada etkinleştirme kararı verme.

## 10. CRM durum değerleri ve mobil durum yönetimi

CRM görev durumları:

- acik
- atandi
- devam_ediyor
- sorun_devam_ediyor
- onay_bekliyor
- duzeltme_bekliyor
- tamamlandi
- kapatildi
- iptal_edildi

CRM görev öncelikleri:

- dusuk
- orta
- yuksek
- kritik

CRM görev türleri:

- bakim
- ariza
- kontrol
- montaj
- muayene
- ziyaret
- malzeme
- idari
- diger

CRM bakım durumları:

- Planlandı
- Devam Ediyor
- Tamamlandı
- İptal Edildi
- Gecikti

CRM destek talebi durumları:

- yeni
- acik
- islemde
- beklemede
- cozuldu
- kapatildi
- atandi
- mudahale
- parca
- onay
- duzeltme
- tamamlandi
- iptal
- cozulemedi
- cozum_yok

CRM destek talebi öncelikleri:

- dusuk
- normal
- yuksek
- acil

Mobil uygulamanın kendi çalışma ve aktarım durumları CRM iş durumlarından ayrı tutulmalıdır.

Örneğin mobil taslak, gönderim bekliyor, gönderiliyor, aktarım başarısız ve sürüm çatışması gibi durumlar CRM iş durumunun yerine geçmemelidir.

CRM ve mobil durumları için ayrıntılı eşleme tablosu oluştur.

Mevcut CRM servisleri tarafından desteklenmeyen geçişleri destekleniyormuş gibi gösterme.

## 11. Entegrasyon ve veri tutarlılığı

CRM görev, bakım ve arıza kayıtlarında sürüm kontrolü bulunmaktadır.

Mobil tasarımda aşağıdaki durumlar dikkate alınmalıdır:

- Görev atamasının değiştirilmesi.
- Görevin iptal edilmesi.
- Personel hesabının pasifleştirilmesi.
- Aynı görevin eşzamanlı güncellenmesi.
- Eski sürümle işlem gönderilmesi.
- Fotoğraf yüklemesinin başarısız olması.
- Aynı isteğin birden fazla kez gönderilmesi.
- CRM Backend'in geçici olarak erişilememesi.
- Yönetici onayının değişmesi.
- Düzeltmeye gönderilen formun yeniden düzenlenmesi.

CRM tarafından döndürülen 409 Conflict yanıtında mobil sistem eski kaydı zorla güncellememelidir.

Komut kimliği ve CRM kayıt sürümü farklı amaçlarla kullanılmalıdır.

Entegrasyon işlemlerinde idempotency yaklaşımı tasarlanmalıdır.

Bir işlemin CRM tarafından kabul edildiği doğrulanmadan başarılı aktarım olarak işaretlenmemelidir.

CRM görev onayının bağlı bakım veya arıza kaydını otomatik tamamlamadığı tespit edilmiştir. Bu nedenle görev, bakım ve arıza sonuçlarının koordinasyonu ayrı entegrasyon iş kuralı olarak belgelenmelidir.

## 12. Güvenlik ve veri yaşam döngüsü

Her tablo için aşağıdaki konuları değerlendir:

- Kişisel veri içerip içermediği.
- Veriye erişebilecek roller.
- Oluşturma yetkisi.
- Okuma yetkisi.
- Güncelleme yetkisi.
- Silme yetkisi.
- Fiziksel silme veya mantıksal silme yaklaşımı.
- Tarihsel kayıtların korunması.
- Saklama ve imha gereksinimleri.

Parola hashleri, refresh token hashleri, bildirim tokenları, müşteri imzaları ve fotoğraf erişim referansları güvenlik açısından ayrıca değerlendirilmelidir.

Saklama süreleri konusunda mevcut gereksinimlerde karar bulunmuyorsa süre uydurma. Açık karar olarak belirt.

## 13. Veritabanı dokümantasyonu

Aşağıdaki dokümanları oluştur:

### docs/database/01-database-overview.md

İçerik:

- Veritabanı tasarım amacı.
- Mimari kararlar.
- CRM ve mobil veri sahipliği.
- Veritabanı isimlendirme standartları.
- Tasarım ilkeleri.
- Multi-tenant yaklaşımı.
- Veritabanı sınırları.

### docs/database/02-table-catalog.md

22 tablonun her biri için:

- Tablo adı.
- İşlevi.
- Bağlı olduğu modül.
- Veri sahibi.
- Primary key.
- İlişkili tablolar.
- Karşıladığı gereksinimler.
- Veri yaşam döngüsü.

### docs/database/03-data-dictionary.md

Her tablonun bütün sütunları için aşağıdaki sütunlardan oluşan Markdown tabloları hazırla:

- Sütun adı
- Veri tipi
- Uzunluk veya hassasiyet
- Nullable
- Varsayılan değer
- PK
- FK
- UNIQUE
- CHECK
- Açıklama

Hiçbir sütunu açıklamasız bırakma.

### docs/database/04-database-relationships.md

İçerik:

- Primary key ilişkileri.
- Foreign key ilişkileri.
- Bileşik foreign key ilişkileri.
- Cardinality değerleri.
- Optional ve mandatory ilişkiler.
- ON DELETE davranışları.
- ON UPDATE davranışları.
- Harici CRM referansları.
- Normalizasyon değerlendirmesi.

### docs/database/05-database-erd.md

22 tabloyu içeren Mermaid ER diyagramı oluştur.

Diyagramda:

- Tablo isimleri.
- Primary key alanları.
- Foreign key alanları.
- Önemli sütunlar.
- İlişki yönleri.
- Cardinality değerleri.

bulunmalıdır.

CRM veritabanı referanslarını mobil veritabanının fiziksel foreign key ilişkileri olarak gösterme.

Gerekirse okunabilirliği artırmak için modül bazlı ek ER diyagramları oluştur.

### docs/database/06-constraints-and-indexes.md

İçerik:

- Primary key kısıtlamaları.
- Foreign key kısıtlamaları.
- UNIQUE kısıtlamaları.
- NOT NULL kısıtlamaları.
- CHECK kısıtlamaları.
- Bileşik indexler.
- Tenant kapsamlı indexler.
- Gereksiz index tekrarlarının değerlendirilmesi.

Her indexin hangi sorgu veya kullanım senaryosunu desteklediğini açıkla.

### docs/database/07-crm-data-mapping.md

İçerik:

- CRM ve mobil veri eşlemeleri.
- CRM referans kimlikleri.
- Ortak veri sahipliği kuralları.
- CRM ve mobil durum eşlemeleri.
- Entegrasyon gereksinimleri.
- Sürüm kontrolü.
- Idempotency yaklaşımı.
- Hata ve çatışma senaryoları.
- CRM tarafında gerekli geliştirmeler.
- Henüz doğrulanmamış API davranışları.

### docs/database/08-database-security.md

İçerik:

- Multi-tenant veri izolasyonu.
- Rol bazlı veri erişimi.
- Kişisel veri güvenliği.
- Mobil oturum güvenliği.
- Dosya erişim güvenliği.
- İmza verisi güvenliği.
- Entegrasyon güvenliği.
- Veri saklama ve silme yaklaşımı.

### docs/database/09-database-requirements-traceability.md

Mevcut PDD-002 gereksinimlerini incele.

Her tabloyu ilgili gerçek FR, NFR, DR ve BR kimlikleriyle eşleştir.

Yeni veya gerçekte bulunmayan gereksinim kimlikleri üretme.

Veritabanı tasarımıyla doğrudan ilişkili olmayan gereksinimleri gerekçesiyle belirt.

### docs/database/10-open-design-decisions.md

İçerik:

- Kesinleşmiş kararlar.
- Önerilen ancak onaylanmamış kararlar.
- CRM entegrasyon eksiklikleri.
- Gereksinimlerle olası çelişkiler.
- Mobil kimlik doğrulama protokolü.
- Bakım onay mekanizması.
- Fotoğraf ve imza depolama yöntemi.
- Form sürümleme yaklaşımı.
- Bildirim altyapısı.
- Çevrimdışı çalışma kapsamı.
- Akademik tablo sayısı şartına ilişkin değerlendirme.

## 14. PDD arşivleme

Bu promptun özgün metnini aşağıdaki dosyada eksiksiz sakla:

docs/prompts/003-database-design.md

Promptun metnini değiştirme, özetleme veya yeniden yazma.

docs/prompts/README.md dosyasına PDD-003 aşamasını ekle.

Ana README.md dosyasını yeni veritabanı dokümantasyonuna bağlantı verecek şekilde güncelle.

PDD-001 ve PDD-002 özgün prompt dosyalarını değiştirme.

Mevcut gereksinim dokümanlarında değişiklik gerektiren bir durum tespit edersen doğrudan değiştirmek yerine açık kararlar dokümanında raporla.

## 15. Bu aşamanın sınırları

Bu çalışma yalnızca veritabanı tasarımı ve dokümantasyon aşamasıdır.

Aşağıdaki işlemleri gerçekleştirme:

- PostgreSQL veritabanı oluşturma.
- Mevcut veritabanına bağlanarak değişiklik yapma.
- CREATE TABLE çalıştırma.
- Migration dosyası oluşturma veya çalıştırma.
- Entity sınıfı oluşturma.
- Repository sınıfı oluşturma.
- Service sınıfı oluşturma.
- Controller sınıfı oluşturma.
- Flutter model veya ekranı oluşturma.
- Backend yapılandırmasını değiştirme.
- Yeni bağımlılık ekleme.
- CRM projesine müdahale etme.
- Test verisi oluşturma.
- Git commit veya push yapma.

Fiziksel veritabanı kurulumu PDD-004 kapsamında gerçekleştirilecektir.

## 16. Kabul kriterleri

Çalışma tamamlandığında aşağıdaki kontrolleri gerçekleştir:

1. Önerilen 22 tablonun tamamı değerlendirilmiş olmalıdır.
2. Her tablonun gerçek bir işlevi açıklanmalıdır.
3. Bütün sütunların veri tipleri belirlenmelidir.
4. Primary key ve foreign key ilişkileri eksiksiz belgelenmelidir.
5. Cardinality değerleri belirlenmelidir.
6. Tenant izolasyonu ilişkilerde korunmalıdır.
7. CRM harici referansları doğru gösterilmelidir.
8. Veri sahipliği çelişkileri raporlanmalıdır.
9. ER diyagramı ile veri sözlüğü tutarlı olmalıdır.
10. Indexler gerekçelendirilmelidir.
11. Mevcut gereksinim kimlikleriyle izlenebilirlik kurulmalıdır.
12. Markdown bağlantıları kontrol edilmelidir.
13. PDD-003 özgün promptu arşivlenmelidir.
14. Frontend ve backend kaynak kodları değiştirilmemelidir.
15. Önceki PDD arşivleri korunmalıdır.
16. Fiziksel veritabanı üzerinde değişiklik yapılmamalıdır.
17. Açık tasarım kararları kesinleşmiş kararlar gibi sunulmamalıdır.

## 17. Sonuç raporu

Çalışma sonunda Türkçe olarak aşağıdaki bilgileri raporla:

- Oluşturulan dokümanlar.
- Değerlendirilen tablo sayısı.
- Tasarlanan toplam sütun sayısı.
- Primary key sayısı.
- Foreign key sayısı.
- UNIQUE ve CHECK kısıtlamalarının sayısı.
- Önerilen index sayısı.
- ER diyagramının durumu.
- Gereksinim izlenebilirliği sonuçları.
- Normalizasyon değerlendirmesi.
- Multi-tenant güvenlik değerlendirmesi.
- CRM entegrasyonunda gerekli geliştirmeler.
- Tespit edilen tasarım problemleri.
- Onayımıza ihtiyaç duyulan kararlar.
- Kabul kriterlerinin sonuçları.
- Değiştirilen dosyalar.
- Değiştirilmediği doğrulanan dosyalar.
- PDD-003 arşivleme sonucu.

Doğrulamadığın bir işlemi tamamlanmış olarak raporlama.

Veritabanı tasarım dokümantasyonunu tamamladıktan sonra dur ve sonraki talimatımızı bekle.