# PDD-023.1 – Temel Müşteri ve Asansör Detayları Ekranı

Yalnızca Müşteri ve Asansör Detayları ekranının temel Flutter arayüzünü oluştur. Paylaştığım görseli tasarım referansı olarak kullan.

## Yapılacak iş

`customer_detail_screen.dart` dosyasını oluştur.



Mevcut Müşteriler ekranındaki müşteri kartına Detaylar bağlantısı ekle. Seçilen gerçek müşteri kimliğini detay ekranına aktar. Mevcut Görevleri Gör bağlantısını koru.



Ekranda aşağıdaki bölümlerin temel yerleşimini oluştur:

- Geri dönüş butonu ve Müşteri Detayı başlığı.
- Müşteri kimlik kartı.
- Dört istatistik kartı: Binalar, Asansörler, Aktif Görevler, Açık Arızalar.
- Müşteri iletişim bilgileri ve hizmet adresi.
- Bina ve asansör seçim alanları.
- Teknik özellikler.
- Kontrol ve kullanım bilgileri.
- Bakım bilgileri.
- Aktif görevler ve yaklaşan bakım planları.
- Teknik işlem geçmişi.
- Değiştirilen parçalar.
- Raporlar ve teknik belgeler.
- Asansör fotoğrafları.
- Kurumsal bilgilendirme kartı.

Ayrıntılı bölümlerde açılabilir ve kapanabilir kartlar kullan.



Mevcut müşteri modelindeki gerçek bilgileri kullanabilirsin. Diğer alanlarda henüz veri bulunmadığını belirt. Sahte müşteri, bina, asansör veya teknik kayıt oluşturma.



Mevcut lacivert ve turkuaz tasarımı koru. Beş sekmeli alt navigasyonda Müşteriler aktif kalmalıdır. Geri dönüşte mevcut müşteri listesi ve filtre durumu korunmalıdır.



Ekran salt okunur olmalıdır.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca customers_screen.dart, yeni detay ekranı ve gerekli navigasyon bağlantılarını incele.
- Mevcut ortak bileşenleri yeniden kullan.
- Önceki PDD belgelerini topluca okuma.
- Backend veya veritabanını değiştirme.
- Yeni API, migration veya bağımlılık oluşturma.
- Ayrı bina veya asansör detay ekranı oluşturma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

Manuel kontrolleri kullanıcı gerçekleştirecektir.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/CustomerElevator/023-01-customer-elevator-detail-base-ui.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme; kullanıcı daha sonra ekleyecektir.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-023.2 aşamasına geçme.
