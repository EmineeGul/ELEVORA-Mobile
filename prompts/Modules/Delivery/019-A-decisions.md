# PDD-019-A – Teknik Karar Onayı

PDD-019 kapsamında sunduğun 14 teknik kararın tamamını onaylıyorum.



Bu onay promptunu hiçbir değişiklik yapmadan `prompts/Modules/Delivery/019-A-decisions.md` dosyasına arşivle. SHA-256 eşleşmesini doğrula ve prompt indeksini güncelle.



Aşağıdaki kararlar onaylanmıştır:

1. Mevcut `musteri_imzalari` tablosunun genişletilmesi.
2. V10 migration oluşturulması.
3. Flutter CustomPainter ile dijital imza geliştirilmesi.
4. Önerilen PNG biçimi, dosya boyutu ve çözünürlük sınırları.
5. İmzaların özel depolama alanında korunması.
6. Rapor sürümü, değişmez içerik kopyası ve imza geçersizleştirme mekanizması.
7. Gerekçeli imzasız gönderime izin verilmesi.
8. Teslim beyanı ve ayrı kişisel veri bilgilendirmesi.
9. Mevcut görev gönderim akışına teslim aşamasının entegre edilmesi.
10. Önceki görevlerin geriye dönük uyumluluğunun korunması.
11. Mevcut rol ve organizasyon yetkilerinin korunması.
12. Eşzamanlı kayıt, transaction ve mükerrer gönderim güvenliği.
13. Revizyon ve imza geçmişinin korunması.
14. İzole test ortamı ve manuel kabul yaklaşımı.

## Ek bağlayıcı kurallar

- Müşteri imza vermediğinde görev gerekçeli olarak yönetici onayına gönderilebilsin. Ancak müşteri tarafından onaylanmış veya teslim alınmış gibi gösterilmesin.
- Müşteri imzası teknik güvenlik kararlarını değiştirmesin.
- Raporun imzalanan içeriği değiştiğinde yeniden imza alınması zorunlu olsun.
- Sayacın doğal ilerlemesi tek başına imzayı geçersizleştirmesin.
- Sayaç yalnızca başarılı nihai gönderim sonrasında durdurulsun.
- İmza kaydetme işlemi görevi otomatik olarak tamamlamasın.
- Dosya depolama ve veritabanı işlemleri arasındaki tutarlılık korunsun. Başarısız işlemlerde sahipsiz dosya veya geçersiz dosya referansı bırakılmasın.
- İmza saklama politikasının kesinleştirilmesi üretime geçiş öncesi açık gereksinim olarak belgelensin.
- Mevcut yönetici öz onay engeli korunsun.
- Önceki PDD modüllerinin işlevleri bozulmasın.

## Veritabanı onayı

V9 ve V10 migration dosyalarının izole PostgreSQL ortamında uygulanmasını ve test edilmesini onaylıyorum.



Yerel `elevora_mobile_db` veritabanına V9 ve V10 uygulanması için geliştirme ve testler tamamlandıktan sonra ayrıca onayımı bekle.

## Geliştirme talimatı

Artık yalnızca plan veya teknik değerlendirme hazırlayıp durma.



PDD-019 kapsamındaki bütün backend, frontend, veritabanı, güvenlik, test ve dokümantasyon çalışmalarını eksiksiz gerçekleştir.



Paylaştığım Stitch görselini tasarım referansı olarak kullan. Stitch promptunu daha sonra ben sağlayacağım.

- CRM projesine müdahale etme.
- Android emülatörünü otomatik başlatma.
- Emülatörde otomatik etkileşim gerçekleştirme.
- Git commit veya push yapma.
- Mevcut kullanıcı verilerini silme.
- Başlattığın geçici süreçleri işlem sonunda kapat.
- 8082 portunu başlangıçta ve bitişte kontrol et.
- Maven verify, Flutter test ve Flutter analyze çalıştır.
- Önceki PDD promptlarını değiştirme.
- Gerçekleştirilmemiş testleri başarılı olarak raporlama.

Geliştirme tamamlandığında ayrıntılı sonuç raporunu sun ve kullanıcı onayını bekle.