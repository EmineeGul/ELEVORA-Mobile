# PDD-025.7 ve PDD-025.8 – Toplu Okunma ve Kritik Bildirim Yönetimi

Yalnızca mevcut Bildirim Merkezi ekranındaki toplu okunma işlemini, bildirim sayaçlarını ve kritik bildirim alanlarını geliştir. Stitch tasarımını koru.

## PDD-025.7 – Tümünü Okundu İşaretleme ve Sayaçlar

- Tümünü Okundu İşaretle bağlantısını etkinleştir.
- İşlem öncesinde kullanıcıya onay penceresi göster.
- Mevcut toplu güncelleme servisi varsa yeniden kullan; yoksa uygun endpoint oluştur.
- Yalnızca doğrulanmış kullanıcının kendi organizasyonundaki bildirimlerini güncelle.
- İşlem, aktif filtrelerden ve yüklenen sayfalardan bağımsız olarak kullanıcının tüm okunmamış bildirimlerini kapsasın.
- Okunma tarihlerini tutarlı şekilde güncelle.
- İşlemi idempotent ve transaction kontrollü gerçekleştir.
- Bildirim Merkezi istatistiklerini ve Ana Sayfa bildirim zili sayacını güncelle.
- Okunmamış bildirim bulunmadığında butonu pasif bırak.
- Yükleme, başarı ve hata durumlarını yönet.
- Başarısız işlemde mevcut bildirim durumlarını koru.

Toplu okunma işlemi bildirimleri silmesin veya görev durumlarını değiştirmesin.

## PDD-025.8 – Acil ve İşlem Gerektiren Bildirimler

- Acil bildirim uyarı kartını gerçek backend verilerine bağla.
- Acil bildirim sayısını mevcut güvenilir öncelik bilgilerine göre göster.
- Acil Bildirimleri Gör bağlantısını ilgili filtreye bağla.
- İşlem Gerektiren istatistik kartını ilgili filtreye bağla.
- Acil ve işlem gerektiren bildirimlerde uygun renk, ikon ve durum etiketi kullan.
- Bekleyen düzeltme taleplerini mevcut görev durumlarına göre değerlendir.
- İşlem gerektirme durumunu yalnızca doğrulanabilir operasyonel kayıtlardan belirle.
- Bildirimin okunmasıyla işlem gerektirme durumunu birbirinden bağımsız tut.
- Acil bildirim bulunmadığında uyarı kartını gizle.
- Bilinmeyen değerleri sıfır olarak gösterme.

Mevcut zorunlu düzeltme bildirimi ve yönetici onayı tercih kurallarını koru.



Yeni acil bildirim üretme mekanizması oluşturma.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, bildirim ekranı, provider, repository, bildirim zili ve zorunlu backend dosyalarını incele.
- Önceki PDD belgelerini topluca okuma.
- Mevcut servisleri ve widgetları yeniden kullan.
- Gereksiz refactoring yapma.
- Yeni tablo, migration veya bağımlılık ekleme. Zorunluysa gerekçesini bildir ve onay bekle.
- Bildirim detayları ve arşivleme işlemlerini henüz geliştirme.
- CRM veya Firebase entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Notifications/025-07-08-bulk-read-and-critical-notifications.md`



İki aşamayı ayrı ayrı prompt indeksine ekle. Stitch promptunu ve görselini arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver. Veri sınırlılıklarını ve varsa engelleri belirt.



PDD-025.9 aşamasına geçme.
