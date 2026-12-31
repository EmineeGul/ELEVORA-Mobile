# PDD-023.4 ve PDD-023.5 – Müşteri Bilgileri ve Asansör Seçimi

Yalnızca mevcut customer_detail_screen.dart ekranındaki müşteri bilgilerini ve bina/asansör seçim alanlarını işlevsel hale getir. Paylaşılan tasarımı koru.

## PDD-023.4 – Müşteri Kimliği, İstatistikler ve İletişim

- Müşteri kimlik kartını mevcut CustomerDetailProvider verilerine bağla.
- Müşteri adı, kodu ve türünü mevcutsa göster. İsim yoksa gerçek müşteri ID'sini kullan.
- Binalar, Asansörler, Aktif Görevler ve Açık Arızalar istatistiklerini gerçek verilerle doldur.
- Bilinmeyen değerleri çizgiyle göster.
- Yetkili kişi, telefon ve hizmet adresini mevcutsa göster.
- Telefon arama ve yol tarifi için Müşteriler ekranındaki mevcut altyapıyı yeniden kullan.
- Eksik iletişim bilgilerinde ilgili butonları açıklamayla pasif bırak.

## PDD-023.5 – Bina ve Asansör Seçimi

- Gerçek bina bilgileri varsa bina seçim alanını etkinleştir.
- Mevcut benzersiz asansör kimliklerinden dinamik asansör seçim alanı oluştur.
- Asansör adı bulunmuyorsa gerçek asansör ID'sini göster.
- Bina ilişkisi mevcut değilse bina seçimini pasif bırak; asansör seçimi bağımsız çalışabilsin.
- Seçilen asansörü provider üzerinden yönet.
- Asansör bazındaki mevcut görev sayılarını ve bakım tarihlerini seçime göre güncelle.
- Müşteri genel istatistiklerini asansör seçiminden bağımsız tut.
- Yalnızca yetkili API yanıtındaki asansörlerin seçilmesine izin ver.

Sahte bina, asansör, iletişim veya teknik bilgi oluşturma.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca customer_detail_screen.dart, customer_detail_provider.dart, ilgili detay modeli ve gerekli ortak bileşenleri incele.
- Mevcut API ve veri sözleşmesini kullan.
- Backend ve veritabanını değiştirme.
- Yeni tablo, migration veya bağımlılık oluşturma.
- Teknik özellikler, işlem geçmişi ve rapor bölümlerini henüz geliştirme.
- Gereksiz refactoring yapma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build ve emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/CustomerElevator/023-04-05-customer-information-and-elevator-selection.md`



İki aşamayı da prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-023.6 aşamasına geçme.
