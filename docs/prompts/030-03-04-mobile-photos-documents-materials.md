# PDD-030.3 ve PDD-030.4 – Fotoğraf, Belge ve Malzeme Entegrasyonu

Mobil proje: C:\Mobil\ELEVORA Mobile



CRM projesi: C:\crm Bitirme\CRM



Amaç: Saha teknisyeninin mobil uygulamada kaydettiği fotoğrafların, belgelerin ve kullanılan malzemelerin CRM Web görev detayında güvenli şekilde görüntülenmesini sağla.



Mevcut mobil dosya yönetimi, malzeme yönetimi ve CRM entegrasyon altyapısını yeniden kullan.

## Görev 1 – PDD-030.3: Fotoğraf Aktarımı

- Mobilde başarıyla kaydedilen görev fotoğraflarının CRM Web üzerinden erişilebilir olmasını sağla.
- Mevcut özel dosya saklama altyapısını koru.
- Gereksiz fiziksel dosya kopyalamak yerine mevcut mimariyle uyumlu, yetkilendirilmiş backendler arası dosya erişimini tercih et.
- CRM görev detayında fotoğraf önizleme, büyütme ve güvenli indirme imkânı sağla.
- Fotoğraf açıklamasını, kategorisini, kayıt zamanını ve ilgili teknisyeni gerçek verilerle göster.
- Yalnızca yeni eklenen veya değiştirilen fotoğrafları senkronize et.
- Her 30 saniyelik taslak kaydında aynı fotoğrafı tekrar aktarma.
- Benzersiz dosya kimliğiyle mükerrer kayıtları engelle.
- Mobilde silinen fotoğrafların CRM'de güncel durumunu doğru yansıt.
- Başarısız aktarımlarda mobildeki fotoğrafı kaybetme.
- Dosya boyutu, türü ve mevcut güvenlik kontrollerini koru.
- Dosyaları herkese açık URL üzerinden sunma.
- CRM yöneticisinin yalnızca kendi şirketine ait yetkili görev fotoğraflarına erişmesini sağla.

## Görev 2 – PDD-030.4: Belge ve Malzeme Aktarımı

- Mobilde göreve eklenen belgelerin CRM Web görev detayında listelenmesini ve güvenli şekilde indirilmesini sağla.
- Fotoğraf aktarımı için kullanılan güvenli dosya erişim mekanizmasını belgelerde de yeniden kullan.
- Kullanılan ve değiştirilen malzemeleri mevcut mobil kayıtlar üzerinden CRM'e aktar.
- Malzeme adı, miktarı, birimi, seri numarası, değiştirilen parça bilgileri ve açıklamaları mevcut gerçek alanlar üzerinden göster.
- Eksik alanlar için sahte değer üretme.
- Eklenen, güncellenen veya silinen malzeme kayıtlarının CRM tarafında doğru yansımasını sağla.
- Mükerrer malzeme kaydı oluşturma.
- Taslak malzeme bilgilerinin aktarılması nedeniyle CRM stok miktarlarını otomatik düşürme.
- CRM yöneticisinin saha kayıtlarını salt okunur olarak incelemesini sağla.
- Mevcut görev detay ekranında ilgili fotoğraf, belge ve malzeme bölümlerini kullan; gereksiz yeni sayfa oluşturma.

## Ortak güvenlik ve performans kuralları

- Mevcut CRM–mobil servis tokenı güvenliğini kullan.
- Personel, organizasyon ve görev izolasyonunu koru.
- Dosya erişimlerinde her istekte gerekli yetki kontrollerini gerçekleştir.
- PDD-028 güvenli oturum yönetimini bozma.
- PDD-030.1 otomatik taslak kaydetme mekanizmasını koru.
- PDD-030.2 kontrol listesi aktarımını bozma.
- CRM görev detayındaki mevcut 15 saniyelik yenileme mekanizmasını yeniden kullan.
- Her yenilemede fotoğraf ve belgelerin tamamını yeniden indirme.
- Dosyaları ihtiyaç halinde yükle.
- Eş zamanlı ve mükerrer aktarım isteklerini engelle.
- Geçici bağlantı hatalarında mevcut başarılı kayıtları koru.
- Başarısız CRM aktarımını başarılı gösterme.
- Mevcut güvenli tekrar mekanizması varsa kullan; yoksa sınırlamayı raporla.
- Yeni WebSocket, Redis, Kafka veya kapsamlı senkronizasyon altyapısı oluşturma.
- Servis raporu, müşteri imzası ve yönetici onayına bu aşamada müdahale etme.

## Token tasarrufu kuralları

- Yalnızca ilgili fotoğraf, belge, malzeme, CRM aktarım servisleri ve görev detay ekranı dosyalarını incele.
- Geçerli AGENTS.md talimatlarına uy.
- Tüm repoyu tarama.
- Önceki PDD belgelerini topluca okuma.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Zorunlu olmadıkça yeni tablo oluşturma.
- Migration gerekiyorsa oluştur ancak veritabanına uygulama.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Mevcut veritabanı kayıtlarına doğrudan müdahale etme.
- Commit veya push yapma.

Birleşik promptu PDD arşivine kaydet ve README indeksinde iki aşamayı ayrı ayrı takip et.



En fazla 6 maddelik kısa rapor ver:

1. PDD-030.3 fotoğraf aktarımı sonucu.
2. PDD-030.4 belge ve malzeme aktarımı sonucu.
3. CRM Web görüntüleme davranışı.
4. Güvenlik ve performans önlemleri.
5. Değiştirilen dosyalar ve varsa migration.
6. Bekleyen doğrulamalar ve teknik sınırlamalar.

Her iki aşama için ayrı TAMAM, KISMİ veya EKSİK sonucu ver.



İki görev tamamlandığında dur. Sonraki aşamaya geçme.
