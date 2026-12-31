# PDD-022.4 ve PDD-022.5 – Müşteri İstatistikleri ve Müşteri Kartları

Yalnızca mevcut Müşteriler ekranındaki istatistik kartlarını ve müşteri listesini işlevsel hale getir. Paylaşılan tasarımı koru.

## PDD-022.4 – Müşteri İstatistikleri

Mevcut CustomerProvider verilerini kullanarak dört istatistik kartını doldur:

- Müşteriler
- Asansörler
- Aktif Görevler
- Açık Arızalar

Benzersiz müşteri ve asansörleri say. Mükerrer kayıtları önle. Eksik veya bilinmeyen değerleri sıfır olarak gösterme.



Mevcut API verileri kesin toplam hesaplamak için yetersizse yalnızca gerekli backend sorgusunu ekle.

## PDD-022.5 – Müşteri Kartları

Gerçek müşteri verilerinden dinamik müşteri kartları oluştur.



Kartlarda mevcutsa şu bilgileri göster:

- Müşteri adı, kodu ve türü.
- Bina ve asansör sayısı.
- Aktif görev sayısı.
- Açık arıza sayısı.
- Yaklaşan bakım tarihi.
- Son tamamlanan işlem tarihi.
- Adres ve iletişim bilgileri.

Aktif Görev, Yaklaşan Bakım ve Açık Arıza etiketlerini gerçek verilere göre göster.



Müşteri adı bulunmuyorsa gerçek müşteri ID'sini kullan. Eksik bilgileri uydurma. Bilinmeyen teknik durumu sorunsuz olarak gösterme.



Mevcut görev yönlendirme altyapısı uygunsa ilgili müşterinin yetkili görevlerine geçiş sağla. Yeni müşteri detay ekranı oluşturma.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca customers_screen.dart, customer_provider.dart, customer_summary.dart ve zorunlu bağlantıları incele.
- Mevcut bileşenleri yeniden kullan.
- Gereksiz refactoring yapma.
- Yeni tablo, migration veya bağımlılık oluşturma.
- Arama, filtreleme ve acil müdahale bölümlerini geliştirme.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build ve emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Customers/022-04-05-customer-statistics-and-cards.md`



İki aşamayı da prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-022.6 aşamasına geçme.
