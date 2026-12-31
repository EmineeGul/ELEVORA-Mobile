# PDD-022.3 – Müşteriler API Entegrasyonu

Yalnızca mevcut Müşteriler ekranını `GET /api/customers` endpointine bağla.

## Yapılacak iş

- Backend veri sözleşmesine uygun Flutter müşteri modelini oluştur.
- Mevcut yetkilendirilmiş API istemcisini ve repository mimarisini kullan.
- Müşteri verilerini yönetmek için customer_provider.dart oluştur.
- Müşteriler ekranına gerçek verileri aktar.
- Yükleniyor, bağlantı hatası, tekrar deneme ve boş liste durumlarını ekle.
- Gelen null değerleri güvenli biçimde işle.
- Müşteri adı bulunmuyorsa gerçek müşteri kimliğini göster.
- Gereksiz tekrarlanan API isteklerini önle.

Mevcut navigasyon bağlantısını yalnızca gerekli repository ve provider aktarımı için güncelleyebilirsin.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili müşteri ekranı, API, model, repository, provider ve gerekli navigasyon satırlarını incele.
- Backend ve veritabanını değiştirme.
- Sahte müşteri bilgileri oluşturma.
- İstatistik, ayrıntılı müşteri kartları ve filtreleme geliştirme.
- Yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Customers/022-03-customer-api-integration.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-022.4 aşamasına geçme.
