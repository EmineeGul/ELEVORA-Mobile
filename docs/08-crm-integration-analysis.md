# CRM entegrasyon analizi

## Bulguların kaynağı

Bu belge PDD-002 ile aktarılan Entity, SQL, Controller, servis, güvenlik ve frontend kaynak kod analizini esas alır. CRM projesinin konumu `C:\crm Bitirme\CRM` olarak bildirilmiştir. CRM web tarafında React, backend tarafında Spring Boot ve Java 17 kullanır. Backend için bildirilen port 8081'dir. Analiz 46 tablo oluşturma tanımı ve başlangıç SQL tanımı olmayan 13 Entity tablosu olmak üzere 59 farklı tablo adı bildirir. Çalışan PostgreSQL şeması, tablo sayısı ve API davranışları entegrasyon aşamasında doğrulanacaktır.

## Mevcut iş süreçleri ve mobil ihtiyaçlar

| Alan | Kaynak kod analizinde bildirilen altyapı | Mobil gereksinim veya doğrulama konusu |
|---|---|---|
| Hesap ve organizasyon | Şirketler `organizasyon_id` ile ayrılır. JWT'deki organizasyon ve kullanıcı bilgileri backend erişim kapsamı için kullanılır. Yönetici rolü `yonetici` değeridir. Personel hesapları `kullanicilar` tablosundadır. | Organizasyon, rol ve atama kontrolleri mobil erişim için doğrulanacaktır. |
| Mobil hesap | Personel alanları `access_type`, `mobile_enabled`, `saha_teknisyeni`, `personel_eposta`, `personel_unvan`, `personel_uzmanlik`, `ise_baslama` ve `aktif_mi` olarak bildirilmiştir. Mobil erişim için personel kaydı oluşturulabilir. Mevcut `/api/auth/login`, `MOBILE_ONLY` hesaplara giriş izni vermez. | Mevcut hesaplarla mobil giriş ve yetkilendirme çözümü teknik tasarımda belirlenecektir. |
| Görev | Atama, kontrol listesi, saha notları, görev dosyaları, yönetici onayı ve işlem geçmişi mevcuttur. | Mobil görev akışı mevcut durumları, öncelikleri ve onay kurallarını kullanacaktır. |
| Bakım | Planlama, teknisyen ataması, kontrol listesi, malzeme kullanımı, maliyetler ve tamamlama mevcuttur. Doğrudan bakım kaydına bağlı fotoğraf, müşteri imzası ve bağımsız bakım onayı kaynak analizinde bulunmamıştır. | Bakım fotoğrafı ve müşteri imzası planlanmıştır. Onay akışı veri modeli tasarımında değerlendirilecektir. |
| Arıza ve destek | Fotoğraf, müdahale ve onay süreçleri mevcuttur. | Mobil müdahale ve önce/sonra fotoğrafları mevcut destek iş akışıyla uyumlu olacaktır. |

## Ortak veri modeli adayları

Kaynakta tespit edilen 15 aday şunlardır. İlişki ihtiyaçları ve yeni veri yapısı adayları [veri gereksinimlerinde](04-data-requirements.md) açıklanır.

- Kimlik ve organizasyon: `organizasyonlar`, `kullanicilar`, `roller`, `kullanici_rolleri`.
- Müşteri ve asansör: `musteriler`, `asansorler`, `asansor_fotograflari`.
- Bakım: `bakimlar`.
- Arıza ve destek: `destek_talepleri`, `destek_islemleri`, `destek_fotograflari`.
- Görev: `gorevler`, `gorev_kontrolleri`, `gorev_islemleri`, `gorev_dosyalari`.

## Açık teknik kararlar

- CRM, müşteri, asansör, bakım, arıza ve görev verilerinin ana kaynağıdır. Mobil Spring Boot iskeleti mevcuttur. Mevcut CRM backend'ini genişletme, mobil backend'in CRM ile REST üzerinden konuşması ve diğer entegrasyon seçenekleri teknik tasarımda değerlendirilecektir. CRM backend'inin genişletilmesi kaynak analizindeki öneridir ve karar beklemektedir.
- Mobil girişin hesap ve oturum tasarımı, mobil oturum kayıtlarının gerekliliği, bakım fotoğrafı ile müşteri imzasının veri modeli ve fotoğraf yükleme sınırları belirlenecektir.
- Bakım onayının mevcut görev onayını kullanması veya bağımsız akışla yürütülmesi ve onay geçmişinin saklanması değerlendirilecektir.
- Push bildirim teknolojisi ve bildirim saklama modeli belirlenecektir. Ortak CRM tablolarının akademik 15 tablo şartına sayılması ayrıca netleştirilecektir.
- PDD-002 dokümantasyon aşamasıdır. Ortak veritabanı bağlantısı, veritabanı kopyalama ve yeni kimlik doğrulama sistemi bu aşamanın kapsamı dışındadır.
