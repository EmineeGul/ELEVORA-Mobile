# PDD-020-A – Teknik Karar Onayı

PDD-020 kapsamında sunduğun 19 teknik kararın tamamını onaylıyorum.

Bu onay promptunu hiçbir değişiklik yapmadan `prompts/Modules/TaskHistory/020-A-decisions.md` dosyasına arşivle. SHA-256 eşleşmesini doğrula ve prompt indeksini güncelle.

## Onaylanan teknik kararlar

1. PDD-019 ve PDD-019-R01 altyapısı üzerinden geliştirmeye devam edilmesi.
2. İptal edilen görevlerin toplam geçmiş kayıtlarına dahil edilmesi ancak tamamlanan görev sayısına dahil edilmemesi.
3. İstatistiklerin PostgreSQL üzerinden gerçek ve yetkili görev kayıtlarıyla hesaplanması.
4. Revizyonu devam eden görevlerin yeniden gönderilene kadar Düzeltme İstenen kategorisinde gösterilmesi.
5. Tarih filtrelerinde son doğrulanabilir işlem zamanının kullanılması.
6. Önerilen API sözleşmesi, sayfalama, sıralama ve Türkçe arama yaklaşımı.
7. Mevcut veri kaynaklarından gerçek kronolojik işlem geçmişinin oluşturulması.
8. Mevcut onay kayıtlarından yönetici değerlendirme geçmişinin oluşturulması.
9. Yapılandırılmış düzeltme kategorilerinin şimdilik geliştirilmemesi ve gerçek yönetici açıklamasının gösterilmesi.
10. Geçmiş raporların değişmez gönderim içeriklerinden görüntülenmesi.
11. Mevcut Apache PDFBox 3.0.5 bağımlılığının kullanılması ve açık lisanslı Noto Sans Regular/Bold fontlarının lisanslarıyla birlikte eklenmesi.
12. PDF raporlarının yetkili istek sırasında backend üzerinde üretilmesi ve mevcut Flutter file_picker altyapısıyla kaydedilmesi.
13. Müşteri imza görselinin ilk sürümde PDF içerisine dahil edilmemesi.
14. Önerilen rol, organizasyon ve devredilmiş görev erişim politikalarının uygulanması.
15. Görevlerim ekranında arama alanının üzerinde Onay ve İşlem Geçmişi bağlantı kartının oluşturulması.
16. Mevcut V10 veritabanı şeması üzerinden geliştirme yapılması ve şimdilik V11 migration oluşturulmaması.
17. Yerel V9 ve V10 migration dosyalarının mevcut doğrulanmış durumunun korunması.
18. Mevcut bildirim kayıtlarından gerçek yeni değerlendirme göstergesinin oluşturulması.
19. Önerilen otomatik test ve manuel kabul yaklaşımının uygulanması.

## Ek bağlayıcı kurallar

- Geçmiş raporların değişmez içeriklerini kesinlikle değiştirme.
- Aynı raporun farklı yönetici değerlendirme aşamalarına ait PDF çıktılarının hangi değerlendirme durumunu temsil ettiği açıkça belirlenebilmelidir.
- Önceden oluşturulan onaysız PDF çıktısını sonradan onaylanmış bir belge gibi sunma.
- PDF raporlarında Türkçe karakterler, uzun açıklamalar, sayfa geçişleri ve çok sayfalı içerikler doğru çalışmalıdır.
- PDF içerisinde müşteri imza görseli bulunmamalıdır.
- PDF indirme işlemi gerçekten tamamlanmadan başarı mesajı gösterilmemelidir.
- PDF erişiminde görev, organizasyon, kullanıcı ve gönderim kimliği doğrulanmalıdır.
- Görev devredildiğinde önceki personelin erişimi sonlandırılmalıdır. Yeni personele önceki personelin hassas gönderim kayıtlarına otomatik erişim verilmemelidir.
- Mevcut yönetici yetkilerini ve görev yaşam döngüsünü bozma.
- Revizyon devam ederken gerçek görev durumunu değiştirmeden uygun görüntüleme kategorisini kullan.
- Gerçekleşmemiş olayları işlem geçmişine ekleme.
- Geçmiş yönetici açıklamalarını değiştirme veya silme.
- İstatistiklerde aynı görevi birden fazla sayma.
- Sayfalama, arama ve filtreleme sonuçlarının tutarlılığını koru.
- V11 migration gerçekten gerekli hale gelirse geliştirmeden önce ayrıca onayımı al.

## Geliştirme talimatı

Artık teknik kararlar onaylanmıştır.

Yalnızca planlama veya değerlendirme yaparak durma. PDD-020 ana promptunda belirtilen bütün backend, frontend, PDF üretimi, güvenlik, entegrasyon, test ve dokümantasyon çalışmalarını fiilen gerçekleştir.

Paylaştığım Stitch görselini tasarım referansı olarak kullan. Mevcut kurumsal tasarım dilini ve beş sekmeli alt navigasyonu koru.

Stitch promptunu arşivleme. Daha sonra ben sağlayacağım.

## Çalışma ortamı kuralları

- CRM projesine müdahale etme.
- CRM veritabanına bağlanma.
- Android emülatörünü otomatik başlatma.
- Emülatörde otomatik etkileşim gerçekleştirme.
- Git commit veya push yapma.
- Yerel veritabanına izinsiz test verisi ekleme.
- Mevcut migration dosyalarını değiştirme.
- Kullanıcı verilerini silme.
- Önceki PDD promptlarını değiştirme.
- Başlangıçta ve bitişte 8082 portunu kontrol et.
- Başlattığın geçici süreçleri işlem sonunda kapat.
- Kullanıcıya ait süreçlere müdahale etme.

## Nihai doğrulama

Son kod durumu üzerinden aşağıdaki kontrolleri gerçekleştir:

- Maven verify
- Flutter test
- Flutter analyze
- Git diff --check
- İzole PostgreSQL doğrulaması
- Gerçek PDF üretimi ve içerik doğrulaması
- Türkçe karakterli PDF testi
- Çok sayfalı PDF testi
- Yetkisiz rapor ve PDF erişim testleri
- Geçmiş rapor sürümü testleri
- Önceki modüllerin regresyon testleri

PDD-020 kapsamında belirtilen 38 backend ve 28 Flutter test senaryosunun karşılığını doğrula.

İstenen 12 modül belgesini ve gereksinim izlenebilirlik kayıtlarını eksiksiz tamamla.

Gerçekleştirilmemiş testleri başarılı olarak raporlama.

Geliştirme tamamlandığında ayrıntılı nihai sonuç raporunu sun ve kullanıcı değerlendirmesini bekle.

PDD-021 geliştirmesine geçme.