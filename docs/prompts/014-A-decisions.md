# PDD-014-A · PDD-015

 İkinci geliştirme aşaması: PDD-014

PDD-013 geliştirmesi ve otomatik doğrulamaları tamamlandıktan sonra Kullanılan Malzemeler ve Parça Yönetimi modülüne geç.

Arşivlenen `014-material-and-part-management.md` dosyasındaki bütün gereksinimleri eksiksiz esas al.

Öncelikle mevcut veri modelini incele ve PDD-014'ün geliştirme öncesi karar değerlendirmesini tamamla.

Aşağıdaki genel teknik kararları onaylıyorum:

- Organizasyona bağlı yerel malzeme kataloğu kullanılabilir.
- Mevcut `kullanilan_malzemeler` tablosu korunmalıdır.
- Gerektiğinde ilişkisel veri bütünlüğünü sağlayan yeni tablolar oluşturulabilir.
- Malzeme kullanımı ve parça değişimi kayıtları transaction bütünlüğüyle ilişkilendirilmelidir.
- Parça değişiminde kullanılan malzeme iki kez sayılmamalıdır.
- Farklı ölçü birimleri ayrı hesaplanmalıdır.
- Miktar hesaplamalarında uygun kesin ondalık veri türü kullanılmalıdır.
- Farklı kullanım amaçlarına ait kayıtlar otomatik birleştirilmemelidir.
- Aynı isteğin ağ hatası nedeniyle tekrarlanması çift kayıt oluşturmamalıdır.
- Malzeme ve parça kayıtlarında işlem geçmişi korunmalıdır.
- Fotoğraf ilişkilendirmesinde PDD-013 altyapısı kullanılmalıdır.
- Ek malzeme ihtiyacı gerçekleşmiş malzeme kullanımından ayrı saklanmalıdır.
- Gerçek stok bilgisi yoksa sahte stok miktarı gösterilmemelidir.
- Malzeme kullanımı otomatik stok hareketi oluşturmamalıdır.
- Mevcut görev ve rol yetkileri genişletilmemelidir.

Kesin seri numarası benzersizlik kuralları, miktar hassasiyeti ve üst sınırları, nihai tablo ilişkileri, kayıtların kaydedilme davranışı ve görev tamamlanma koşullarına etkileri henüz açıkça onaylanmamışsa bunları ayrı teknik karar raporunda sun.

Önceden onaylanmış kararlar için tekrar onay isteme.

Ancak yeni yetki, veri kaybı, güvenlik kuralı değişikliği veya onaylanmamış iş kuralı gerektiren işlemleri kendiliğinden uygulama.

PDD-014 için gerekli karar onayı alındıktan sonra geliştirmeyi tamamla.

## Ek kullanıcı onayları

Evet, onaylıyorum. Mevcut NUMERIC(12,3) hassasiyeti korunsun. Miktar sıfırdan büyük olmalı ve bölünemez ölçü birimlerinde tam sayı zorunlu olmalıdır.
Aktif montajlarda organizasyon + katalog + seri numarası benzersizliği sağlansın. Aynı fiziksel parçanın eşzamanlı olarak birden fazla asansöre takılı gösterilmesi engellensin.
Sökülen parçanın geçmiş kayıtları korunsun ve yeniden kullanılması desteklensin. Geçmiş seri numarası kayıtları silinmesin.
Bu kurallar backend ve veritabanı seviyesinde doğrulansın, eşzamanlı kayıt işlemleri test edilsin. Kararlar PDD-014-A belgesinde arşivlensin.

Evet, önerilen teknik kararların tamamını onaylıyorum.
- Her parça değişimi için tek bir ilişkili malzeme kullanım kaydı oluşturulsun ve çift sayım engellensin.
- Her fiziksel seri numaralı parça için ayrı alt kayıt oluşturulsun.
- Ek malzeme ihtiyaçları ve fotoğraf bağlantıları ayrı ilişkisel yapılarda saklansın.
- Kullanıcının onayladığı her kayıt anlık olarak backend'e kaydedilsin.
- Parça değişimi silindiğinde değişim kaydı ve yalnızca ona bağlı malzeme kullanım kaydı mantıksal olarak silinsin. Diğer malzeme kayıtları ve fotoğraflar korunsun.
- “Diğer” seçeneği kullanıldığında açıklama zorunlu olsun.
- Mevcut görev tamamlanma koşulları ve güvenlik kuralları korunsun. Yeni zorunluluk eklenmesin.
- İlişkili kayıt işlemlerinde transaction bütünlüğü sağlansın.
- Mevcut yetkilendirme ve organizasyon izolasyonu korunsun.
Bu kararları PDD-014-A belgesinde eksiksiz arşivle ve ilgili test senaryolarını oluştur.


