# PDD-025.5 ve PDD-025.6 – Bildirim Filtreleme ve Okunma Yönetimi

Yalnızca mevcut Bildirim Merkezi ekranındaki arama, filtreleme ve bireysel bildirim okunma işlemlerini geliştir. Paylaşılan Stitch tasarımını koru.

## PDD-025.5 – Arama ve Gelişmiş Filtreleme

Mevcut arama alanını ve kategori sekmelerini işlevsel hale getir.



Kategori sekmeleri:

- Tümü.
- Okunmamış.
- Görevler.
- Acil.
- Bakımlar.
- Onaylar.
- Duyurular.

Bildirim başlığı, açıklaması ve erişilebilir görev veya müşteri bilgileri üzerinden Türkçe karakter uyumlu arama sağla.



Filtre ikonuna dokunulduğunda alt açılır panel göster.



Filtre seçenekleri:

- Bildirim kategorisi.
- Okunma durumu.
- Öncelik.
- Tarih aralığı.
- İşlem gerektiren bildirimler.

Filtreleri Temizle işlemini ekle.



Mevcut sayfalanmış GET /api/notifications endpointini gerekli filtre parametreleriyle genişlet. Arama ve filtreleme yalnızca yüklenmiş sayfada değil, yetkili kayıtların tamamında çalışsın.



Filtre değiştiğinde sayfalamayı sıfırla. Gereksiz API çağrılarını ve eski sorgu yanıtlarının güncel sonuçları değiştirmesini engelle.



Genel istatistikleri filtrelerden bağımsız tut. Filtrelenmiş sonuç sayısını ayrıca göster.



Desteklenmeyen kategorileri veya veri alanlarını uydurma.

## PDD-025.6 – Okundu ve Okunmadı İşlemleri

Bildirim kartlarının üç noktalı işlem menüsüne aşağıdaki seçenekleri ekle:

- Okundu Olarak İşaretle.
- Okunmadı Olarak İşaretle.

Mevcut okunma güncelleme servisi varsa yeniden kullan. Yoksa mevcut API mimarisine uygun güncelleme endpointi oluştur.



Backend tarafında:

- Bildirim sahipliğini ve organizasyon izolasyonunu doğrula.
- Kullanıcının yalnızca kendi bildirimini güncellemesini sağla.
- Okunma durumunu ve okunma tarihini tutarlı şekilde güncelle.
- Tekrarlanan aynı işlemleri güvenli ve idempotent şekilde yönet.

Flutter tarafında:

- Okunma durumuna göre kart görünümünü güncelle.
- Okunmamış bildirim sayısını güncelle.
- İşlem sırasında tekrarlanan tıklamaları engelle.
- Başarısız işlemde önceki durumu geri yükle ve hata mesajı göster.
- Okunmamış filtresi aktifse listeyi yeni duruma göre güncelle.

Okunma işlemi görev durumunu, acil müdahale durumunu, servis raporu onayını veya düzeltme talebini kesinlikle değiştirmesin.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, bildirim ekranı, provider, model, repository ve zorunlu backend dosyalarını incele.
- Önceki PDD belgelerini topluca okuma.
- Mevcut servisleri ve widgetları yeniden kullan.
- Gereksiz refactoring yapma.
- Yeni tablo, migration veya bağımlılık ekleme. Zorunluysa gerekçesini bildir ve onay bekle.
- Tümünü okundu işaretleme ve arşivleme işlemlerini henüz geliştirme.
- Yeni bildirim üretim mekanizması oluşturma.
- CRM veya Firebase entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Notifications/025-05-06-notification-filtering-and-read-status.md`



İki aşamayı ayrı ayrı prompt indeksine ekle. Stitch promptunu ve görselini arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver. Veri sınırlılıklarını ve varsa engelleri belirt.



PDD-025.7 aşamasına geçme.
