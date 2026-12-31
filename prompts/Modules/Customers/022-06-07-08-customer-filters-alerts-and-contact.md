# PDD-022.6, PDD-022.7 ve PDD-022.8 – Müşteri Ekranı İşlevlerinin Tamamlanması

Yalnızca mevcut Müşteriler ekranına aşağıdaki üç işlevi ekle. Paylaşılan tasarımı koru.

## PDD-022.6 – Arama, Filtreleme ve Sıralama

- Müşteri adı, kodu ve ID üzerinden arama yap.
- Mevcut Türkçe arama desteğini kullan.
- Tümü, Aktif Görevi Olanlar, Bakım Yaklaşanlar ve Arızası Olanlar sekmelerini etkinleştir.
- Filtreleme penceresini ve filtreleri temizleme işlemini ekle.
- Müşteri adına, yaklaşan bakım tarihine ve aktif görev sayısına göre sıralama sağla.
- Arama ve filtreleme birlikte çalışmalıdır.
- Genel istatistik kartlarını filtrelerden bağımsız tut.

## PDD-022.7 – Acil Müdahale Uyarıları

- Gerçek yüksek ve kritik öncelikli açık arıza görevlerinden acil müdahale uyarıları oluştur.
- İlgili müşteriyi, görev numarasını ve önceliği göster.
- Mevcut görev detayına yönlendirme mekanizmasını kullan.
- Tamamlanan ve iptal edilen görevleri dahil etme.
- Mükerrer uyarı oluşturma.
- Gerekli veri mevcut değilse yalnızca ilgili sorguyu genişlet.

## PDD-022.8 – Telefon Arama ve Yol Tarifi

- Müşteri kartlarına telefon arama ve yol tarifi işlemlerini ekle.
- Mevcut bağlantı açma altyapısını kullan.
- Telefon varsa cihazın arama ekranını aç.
- Gerçek adres veya koordinat varsa harita uygulamasını aç.
- Telefon ve adres bilgileri yoksa ilgili butonları pasif göster ve nedenini belirt.
- Sahte telefon, adres veya koordinat oluşturma.
- Yeni bağımlılık gerekirse eklemeden önce kullanıcıya bildir.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili müşteri ekranı, provider, model ve zorunlu API bağlantılarını incele.
- Önceki geliştirmeleri yeniden yazma.
- Gereksiz refactoring yapma.
- Yeni tablo veya migration oluşturma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Customers/022-06-07-08-customer-filters-alerts-and-contact.md`



Üç aşamayı da prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-022.9 aşamasına geçme.
