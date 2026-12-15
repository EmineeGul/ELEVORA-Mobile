# PDD-013-A · PDD-015

 PDD-013 teknik kararlarının onaylanması

Daha önce sunduğun PDD-013 teknik değerlendirmesindeki aşağıdaki kararları onaylıyorum:

1. Mevcut `saha_fotograflari` tablosunun korunarak genişletilmesi.
2. Belgeler için ayrı `saha_belgeleri` tablosunun oluşturulması.
3. Fotoğraf ve belgelerin ortak servis altyapısıyla yönetilmesi.
4. Dosyaların proje dizini dışında, backend tarafından yönetilen özel depolama alanında saklanması.
5. Gelecekte nesne depolama sistemine geçilebilecek bir depolama arayüzünün oluşturulması.
6. Dosyaların kullanıcı onayından sonra ayrı ayrı sunucuya kaydedilmesi.
7. Mantıksal silme ve işlem geçmişinin korunması.
8. Silinen fiziksel dosyalar için 30 günlük saklama süresi.
9. Zorunlu son kanıtın silinmesinin engellenmesi.
10. Mevcut rol ve organizasyon yetkilerinin korunması.
11. V6 migration işleminin önce izole PostgreSQL ortamında doğrulanması.
12. `image_picker`, `file_picker` ve Apache PDFBox bağımlılıklarının uyumluluk kontrolünden sonra kullanılması.

Onaylanan dosya sınırları:

| Özellik | Sınır |
|---|---|
| Fotoğraf biçimleri | JPG, JPEG, PNG |
| Belge biçimi | PDF |
| Dosya başına boyut | 10 MiB |
| Görev başına fotoğraf | 50 |
| Görev başına belge | 20 |
| Görev başına toplam boyut | 250 MiB |
| Organizasyon başına kota | 10 GiB |
| Silinen dosya saklama süresi | 30 gün |

Bu sınırlar merkezi backend yapılandırmasından yönetilmelidir.

Bu onayları ayrıca PDD-013-A karar belgesinde arşivle. Mevcut bir PDD-013-A dosyası varsa üzerine yazma; yeni kararları ayrı bir ek karar belgesinde sakla.

## 6. Dosya güvenliği ve gizlilik

PDD-013 kapsamında aşağıdaki güvenlik kurallarını uygula:

- Dosya uzantısı, MIME türü, dosya imzası ve içerik yapısını doğrula.
- Dosya isimleri üzerinden dizin dışına erişim saldırılarını engelle.
- Dosyaları herkese açık statik kaynak dizinlerinde saklama.
- Dosya görüntüleme ve indirme işlemlerinde backend yetkilendirmesi uygula.
- Organizasyonlar arası dosya erişimini engelle.
- Dosya boyutu ve kota kontrollerini eşzamanlı yüklemelerde de güvenli şekilde uygula.
- Başarısız yüklemelerden kalan geçici dosyaları temizle.
- Orijinal dosya bütünlüğünü SHA-256 ile doğrula.
- EXIF ve GPS bilgilerini ayrıca veritabanına çıkarma.
- Orijinal dosyanın konum bilgisi içerebileceğini kullanıcıya bildir.
- Orijinal dosya ile önizleme dosyasını birbirinden ayır. Önizlemelerde gereksiz EXIF ve GPS bilgilerini kaldır.
- Mantıksal olarak silinen dosyaları normal kullanıcı erişimine kapat.
- Fiziksel temizleme işlemlerini saklama süresine uygun gerçekleştir ve işlem geçmişini koru.
- Zararlı yazılım taraması yapılmıyorsa yapılmış gibi raporlama.

## Ek kullanıcı onayları

Yalnızca açıkça kanıt zorunlu olarak işaretlenen maddeler için son fotoğrafı koru. Yeni zorunluluk ekleme.

Evet, 30 gün sonra otomatik fiziksel silmeyi onaylıyorum.


