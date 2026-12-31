# PDD-023.2 ve PDD-023.3 – Müşteri Detay API ve Flutter Entegrasyonu

Yalnızca mevcut Müşteri ve Asansör Detayları ekranının backend veri servisini ve Flutter bağlantısını geliştir.

## PDD-023.2 – Backend Detay Veri Servisi

`GET /api/customers/{customerId}` salt okunur endpointini oluştur.



Mevcut müşteri ve görev altyapısını yeniden kullan.



Mevcut kayıtlardan aşağıdaki bilgileri döndür:

- Müşteri kimliği ve mevcut genel bilgileri.
- İletişim ve adres bilgileri.
- Bina bilgileri, mevcutsa.
- Müşteriye ait benzersiz ve erişilebilir asansör kimlikleri.
- Asansör bazında aktif görev ve açık arıza sayıları.
- Son tamamlanan bakım ve yaklaşan bakım tarihleri.
- İlgili görev kimlikleri.

Kullanıcı ve organizasyon izolasyonunu backend seviyesinde uygula. URL üzerinden farklı müşteri kimliği gönderilerek yetkisiz verilere erişilmesini engelle.



Yalnızca teknisyenin yetkili olduğu kayıtları döndür.



Mevcut olmayan müşteri, bina ve teknik bilgileri null olarak döndür. Sahte bina ilişkisi oluşturma. Bilinmeyen değerleri sıfır olarak gösterme.

## PDD-023.3 – Flutter ve Backend Entegrasyonu

- Backend veri sözleşmesine uygun detay modelini oluştur.
- Mevcut yetkilendirilmiş API istemcisi ve repository altyapısını kullan.
- Gerekli customer_detail_provider.dart dosyasını oluştur.
- customer_detail_screen.dart ekranını gerçek müşteri kimliği üzerinden API'ye bağla.
- Yükleniyor, hata, tekrar deneme, yetkisiz erişim ve boş veri durumlarını ayır.
- Aşağı çekerek yenileme özelliğini ekle.
- Eski müşteri yanıtlarının yeni seçilen müşteri ekranını güncellemesini engelle.
- Mevcut tasarımı ve navigasyonu koru.

Bu aşamada yalnızca veri altyapısını ve bağlantısını tamamla. Ayrıntılı kartları ve seçim işlevlerini sonraki aşamalara bırak.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca mevcut müşteri API dosyalarını, ilgili görev sorgularını ve detay ekranının zorunlu bağlantılarını incele.
- Mevcut kodları yeniden kullan.
- Önceki PDD belgelerini topluca okuma.
- Gereksiz refactoring yapma.
- Yeni tablo, migration veya bağımlılık oluşturma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/CustomerElevator/023-02-03-customer-detail-api-integration.md`



İki aşamayı da prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver. Veri sınırlılıklarını belirt ve dur. PDD-023.4 aşamasına geçme.
