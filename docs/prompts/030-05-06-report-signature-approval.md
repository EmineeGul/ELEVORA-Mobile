# PDD-030.5 ve PDD-030.6 – Servis Raporu, Müşteri İmzası ve Yönetici Onay Entegrasyonu

Mobil proje: C:\Mobil\ELEVORA Mobile

CRM projesi: C:\crm Bitirme\CRM

Amaç: Teknisyenin mobil uygulamada tamamladığı bakım, arıza ve servis işlemlerinin CRM yöneticisine rapor ve müşteri imzasıyla birlikte sunulmasını, yönetici kararının iki sisteme güvenli şekilde yansımasını sağla.

Mevcut rapor, imza, görev onayı ve CRM entegrasyon altyapısını yeniden kullan.

## Görev 1 – PDD-030.5: Servis Raporu ve Müşteri İmzası

- Mobilde oluşturulan işlem özeti ve servis raporunun CRM görev detayında görüntülenmesini sağla.
- Mevcut rapor sürümü, doğrulama, hash ve değiştirilemez rapor snapshot mekanizmalarını koru.
- Teknik değerlendirmeleri, kontrol listesi cevaplarını, açıklamaları, teknisyen beyanını ve ilgili işlem bilgilerini gerçek rapor kayıtlarından göster.
- Mevcut PDF rapor altyapısı üzerinden güvenli önizleme ve indirme sağla.
- Müşteri imzasını mevcut özel dosya saklama ve yetkilendirilmiş backendler arası erişim mekanizmasıyla CRM'de göster.
- İmzalayan kişi, imza zamanı ve teslim onayı bilgilerini mevcut gerçek kayıtlardan göster.
- İmza alınmamışsa mevcut imzasız teslim gerekçesini göster; imzalanmış gibi sunma.
- İmzanın ilgili rapor sürümü ve hash değeriyle bağlantısını koru.
- Rapor değiştiğinde eski imzayı yeni raporun onayı olarak kullanma.
- Zorunlu rapor ve teknik kontrol doğrulamalarını devre dışı bırakma.
- Fotoğraf, belge ve malzeme entegrasyonlarını mevcut rapor ilişkileriyle uyumlu tut.
- CRM yöneticisinin teknisyen raporunu salt okunur olarak incelemesini sağla.
- Dosyaları fiziksel olarak gereksiz yere kopyalama veya her yenilemede yeniden indirme.

## Görev 2 – PDD-030.6: Yönetici Onayı ve Revizyon

- Teknisyen mobilde Görevi Bitir işlemini gerçekleştirdiğinde mevcut zorunlu doğrulamaları uygula.
- Başarılı doğrulama sonrasında görevi yönetici onayı bekliyor durumuna geçir.
- Onay bekleyen görevi CRM Web yöneticisine mevcut görev detayında göster.
- Mevcut CRM bildirim altyapısıyla yöneticiye onay bekleyen görev bildirimi oluştur.
- CRM yöneticisine Onayla ve Revizyon İste işlemlerini sun.
- Yönetici onayından önce görevi tamamlanmış kabul etme.
- Onay kararını ilgili mobil backend ve görev kaydına güvenli şekilde aktar.
- Onaylanan görevin hem CRM Web hem mobil uygulamada tamamlandı olarak görünmesini sağla.
- İlgili bakım planı ve görev istatistiklerini yalnızca başarılı nihai onay sonrasında mevcut iş kurallarına göre güncelle.
- Revizyon talebinde yönetici açıklamasını zorunlu tut.
- Revizyon gerekçesini mobil görev detayında ve mevcut bildirim merkezinde göster.
- Teknisyenin revizyon istenen görevi mevcut iş akışı üzerinden yeniden başlatıp düzenlemesini ve tekrar onaya göndermesini sağla.
- Önceki rapor sürümlerini, imzaları ve yönetici kararlarını işlem geçmişinde koru.
- Yönetici kararını doğru görev ve rapor sürümüyle ilişkilendir.
- Eski rapor sürümünün yanlışlıkla onaylanmasını engelle.
- Mükerrer onay, revizyon ve bildirim kayıtlarını engelle.
- Eş zamanlı onay ve revizyon isteklerinde tutarlı durum geçişleri sağla.
- Teknisyenin kendi görevini yönetici olarak onaylamasını engelle.
- Backendler arası aktarım başarısızlığında iki sistemi başarılı şekilde güncellenmiş gibi gösterme.
- Mevcut güvenli tekrar mekanizmasını kullan; eksikse sınırlamayı raporla.
- Onay bekleyen veya tamamlanmış görevlerin kontrolsüz düzenlenmesini engelle.

## Ortak güvenlik ve performans

- Mevcut mobil ve CRM görev durumlarını incele, uyumlu eşleştirme kullan.
- İkinci bir görev onay sistemi oluşturma.
- Servis tokenı, kullanıcı rolü, organizasyon ve görev izolasyonunu koru.
- PDD-028 güvenli oturum yönetimini bozma.
- PDD-030.1 otomatik taslak kaydetme mekanizmasını koru.
- Görev onaya gönderilirken devam eden otomatik kayıtların güvenli şekilde sonuçlanmasını sağla.
- PDD-030.2 kontrol listesi entegrasyonunu koru.
- PDD-030.3 ve PDD-030.4 fotoğraf, belge ve malzeme entegrasyonlarını bozma.
- Mevcut 15 saniyelik CRM yenilemesini yeniden kullan.
- Yeni WebSocket, Redis, Kafka veya gereksiz senkronizasyon altyapısı oluşturma.
- Mevcut Stitch tasarımlarını ve navigasyonu koru.

## Token tasarrufu kuralları

- Yalnızca ilgili rapor, müşteri imzası, görev onayı, bildirim, CRM aktarım ve görev detay dosyalarını incele.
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
1. PDD-030.5 servis raporu ve müşteri imzası sonucu.
2. PDD-030.6 yönetici onayı ve revizyon sonucu.
3. CRM ve mobil görev durumlarının senkronizasyonu.
4. Güvenlik, rapor sürümü ve mükerrer işlem kontrolleri.
5. Değiştirilen dosyalar ve varsa migration.
6. Bekleyen doğrulamalar ve teknik sınırlamalar.

Her iki aşama için ayrı TAMAM, KISMİ veya EKSİK sonucu ver.

İki görev tamamlandığında dur. PDD-030.7 aşamasına geçme.