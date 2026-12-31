# PDD-016 – Türkçe Karakter, Klavye ve Arama Uyumluluğunun Sağlanması

## 1. Proje bilgileri

- Proje: ELEVORA Mobile
- Proje dizini: `C:\Mobil\ELEVORA Mobile`
- Frontend: Flutter / Dart
- Backend: Spring Boot / Java 17
- Veritabanı: PostgreSQL 17
- Hedef platform: Android

## 2. PDD prompt arşivleme

Herhangi bir kod değişikliğine başlamadan önce bu promptu eksiksiz ve değiştirmeden aşağıdaki dosyaya kaydet:

`prompts/Screen/016-turkish-character-and-keyboard-support.md`

- Prompt indeksini güncelle.
- Kaynak prompt ile arşivlenen promptun SHA-256 eşleşmesini doğrula.
- Önceki PDD promptlarını değiştirme.
- Alınan yeni teknik kararları gerektiğinde PDD-016-A belgesinde ayrıca arşivle.

## 3. Mevcut problem

Görevlerim ekranındaki görev arama alanında Türkçe karakterlerin girilmesi veya kullanılması sırasında sorun yaşanmaktadır.

Örneğin kullanıcı “bakım” kelimesini yazmak istediğinde noktasız “ı” karakteri nedeniyle sorun yaşamaktadır.

Sorunun kesin kaynağı henüz doğrulanmamıştır.

Bu nedenle doğrudan varsayıma dayalı kod değişikliği yapmadan önce aşağıdaki katmanları incele:

- Android emülatörünün fiziksel ve sanal klavye yapılandırması.
- Flutter dil ve yerelleştirme yapılandırması.
- TextField ve TextFormField bileşenleri.
- TextInputFormatter kullanımları.
- Karakter doğrulama kuralları ve düzenli ifadeler.
- Frontend arama ve filtreleme algoritmaları.
- HTTP isteklerinin karakter kodlaması.
- Backend arama sorguları.
- Java büyük ve küçük harf dönüşümleri.
- PostgreSQL karakter kodlaması ve karşılaştırma davranışı.

Birden fazla sorun tespit edilirse tamamını gider.

## 4. Türkçe karakter desteği

Uygulamanın bütün uygun metin giriş alanlarında aşağıdaki karakterler desteklenmelidir:

- ç, Ç
- ğ, Ğ
- ı, I
- i, İ
- ö, Ö
- ş, Ş
- ü, Ü

Türkçe karakterler giriş sırasında silinmemeli, reddedilmemeli veya bozulmamalıdır.

Kullanıcının yazdığı orijinal metin veritabanına doğru şekilde kaydedilmeli ve yeniden görüntülenmelidir.

Ancak e-posta, sayısal miktar, teknik kod ve diğer özel biçimli alanların mevcut geçerli doğrulama kuralları korunmalıdır.

## 5. Türkçe klavye ve yerelleştirme

Flutter uygulamasının mevcut yerelleştirme yapılandırmasını incele.

Gerekliyse:

- Türkçe `tr_TR` yerel ayarını destekle.
- `flutter_localizations` yapılandırmasını ekle veya düzelt.
- Material, Widgets ve Cupertino yerelleştirme desteğini doğrula.
- Türkçe tarih, saat ve sayı gösterimlerini mevcut iş kurallarına uygun şekilde destekle.
- Metin alanlarında Türkçe karakterleri engelleyen gereksiz giriş kısıtlamalarını kaldır.
- Android klavyesiyle uyumlu metin giriş türlerini kullan.

Flutter yerelleştirmesinin Android klavyesinin dilini tek başına değiştirmediğini dikkate al.

Sorun Android emülatörünün klavye ayarından kaynaklanıyorsa kullanıcıya Türkçe klavye eklemek için gerekli manuel adımları raporla.

Özel bir sanal klavye geliştirme. Kullanıcının Android sistem ayarlarını otomatik değiştirme.

## 6. Türkçe arama desteği

Görevlerim ekranı başta olmak üzere uygulamadaki mevcut arama alanlarını incele.

Arama işlemlerinde:

- Büyük ve küçük harf farklılıkları kullanıcıya engel olmamalıdır.
- Türkçe karakterli ve Türkçe karaktersiz arama desteklenmelidir.
- Türkçe I, İ, ı ve i karakterlerinin farklılıkları dikkate alınmalıdır.
- Unicode normalizasyonu doğru uygulanmalıdır.
- Başlangıç ve bitiş boşlukları arama sonucunu gereksiz yere etkilememelidir.
- Mevcut kısmi eşleşme davranışı korunmalıdır.

Aşağıdaki aramalar ilgili kayıtları bulabilmelidir:

| Veritabanındaki metin | Kullanıcının araması |
|---|---|
| Bakım | bakım |
| Bakım | bakim |
| Bakım | BAKIM |
| Arıza | ariza |
| Arıza | ARIZA |
| Güvenlik | guvenlik |
| Değişim | degisim |
| Ölçüm | olcum |
| Şirket | sirket |
| Çalışma | calisma |
| İstanbul | istanbul |
| Işık | isik |

Arama için oluşturulan normalize edilmiş değerler yalnızca arama ve karşılaştırma amacıyla kullanılmalıdır.

Orijinal kayıtların Türkçe karakterleri kesinlikle değiştirilmemelidir.

Örneğin “Bakım İşlemi” kaydı veritabanında “Bakim Islemi” biçimine dönüştürülmemelidir.

## 7. Frontend geliştirmesi

Mevcut mimariye uygun ortak ve yeniden kullanılabilir bir Türkçe arama normalizasyonu yardımcı bileşeni oluştur.

Aynı arama algoritmasını farklı ekranlarda gereksiz yere tekrar yazma.

Özellikle aşağıdaki mevcut ekranları incele:

- Görevlerim.
- Görev Detayı.
- Bakım İşlemi.
- Arıza ve Servis İşlemi.
- Fotoğraf ve Belge Yönetimi.
- Malzeme ve Parça Yönetimi.
- Şirket yöneticisinin atanmış görevleri.
- Mevcut diğer arama ve metin giriş alanları.

Henüz geliştirilmemiş ekranları bu çalışma kapsamında oluşturma.

## 8. Backend geliştirmesi

Backend tarafında Türkçe karakterlerin doğru alınmasını, işlenmesini, saklanmasını ve döndürülmesini doğrula.

- JSON istek ve yanıtlarında UTF-8 uyumluluğunu kontrol et.
- Türkçe karakterleri engelleyen hatalı doğrulama kurallarını düzelt.
- Java karakter dönüşümlerinde yerel ayar kaynaklı hataları önle.
- Arama normalizasyonunu ortak ve test edilebilir bir yapı üzerinden yönet.
- Frontend ve backend arama davranışlarının tutarlı olmasını sağla.
- Parametreli sorgu kullanımını ve SQL injection korumasını sürdür.
- Organizasyon izolasyonu ve mevcut rol yetkilerini koru.

Türkçe arama normalizasyonunu kimlik doğrulama, parola, seri numarası benzersizliği veya teknik kimlik karşılaştırmalarında kullanma.

## 9. PostgreSQL doğrulaması

Mevcut `elevora_mobile_db` veritabanını incele.

- UTF-8 karakter kodlamasını doğrula.
- Türkçe karakterlerin doğru saklandığını kontrol et.
- Türkçe karakter içeren kayıtların doğru okunmasını doğrula.
- Mevcut arama sorgularını incele.
- Arama performansını ve mevcut indeksleri değerlendir.

Veritabanını silme veya yeniden oluşturma.

Mevcut kayıtları topluca değiştirme.

Yeni PostgreSQL eklentisi, collation değişikliği veya migration gerekirse teknik gerekçesini sun ve uygulamadan önce kullanıcı onayı al.

Gerekli değilse yeni migration oluşturma.

## 10. Test senaryoları

En az aşağıdaki senaryoları doğrula:

1. Türkçe karakterlerin metin alanlarına girilebilmesi.
2. Noktasız “ı” karakterinin doğru işlenmesi.
3. Büyük “İ” karakterinin doğru işlenmesi.
4. “bakım” aramasının ilgili görevleri bulması.
5. “bakim” aramasının aynı ilgili görevleri bulması.
6. “BAKIM” aramasının çalışması.
7. “ariza” aramasının “Arıza” kayıtlarını bulması.
8. Türkçe karakter içeren açıklamaların kaydedilmesi.
9. Kaydedilen açıklamaların bozulmadan yeniden görüntülenmesi.
10. Fotoğraf ve belge açıklamalarında Türkçe desteği.
11. Malzeme aramalarında Türkçe desteği.
12. Türkçe karakterli ve karaktersiz kısmi aramalar.
13. Unicode birleşik ve ayrıştırılmış karakterlerin karşılaştırılması.
14. Boş arama davranışının korunması.
15. Sonuç bulunamadığında mevcut boş durum ekranının gösterilmesi.
16. E-posta ve parola doğrulamalarının bozulmaması.
17. Sayısal alanların mevcut doğrulamalarının korunması.
18. Organizasyonlar arası kayıtların arama sonucunda gösterilmemesi.
19. Mevcut görev, bakım ve arıza modüllerinin regresyon testleri.
20. Orijinal Türkçe kayıtların değiştirilmediğinin doğrulanması.

Gerekli backend unit, integration ve Flutter unit/widget testlerini oluştur.

Gerçek Android klavyesiyle yazma işlemini otomatik olarak doğrulamadıysan bunu açıkça belirt.

## 11. Mevcut tasarımın korunması

Bu çalışma bir arayüz tasarım değişikliği değildir.

- Mevcut Stitch tasarımlarını koru.
- Renk paletini değiştirme.
- Ekran yerleşimlerini değiştirme.
- Alt navigasyon yapısını değiştirme.
- Yeni ekran oluşturma.
- Mevcut işlevleri kaldırma.

Yalnızca Türkçe karakter, klavye uyumluluğu, yerelleştirme ve arama sorunlarını gider.

## 12. PDD dokümantasyonu

Aşağıdaki dizini oluştur:

`docs/modules/turkish-language-support/`

Bu dizinde aşağıdaki belgeleri hazırla:

- `01-requirements.md`
- `02-root-cause-analysis.md`
- `03-technical-implementation.md`
- `04-test-results.md`
- `05-manual-acceptance.md`
- `06-design-decisions.md`

README, prompt indeksi ve gereksinim izlenebilirlik matrisini güncelle.

Her gereksinimin ilgili kod ve test karşılığını göster.

## 13. Çalışma sınırları

- CRM projesine müdahale etme.
- CRM entegrasyonu yapma.
- PostgreSQL servisini otomatik yeniden başlatma.
- Veritabanını sıfırlama.
- Önceki migration dosyalarını değiştirme.
- Android emülatörünü otomatik başlatma.
- Otomatik klavye, fare veya dokunma işlemi gerçekleştirme.
- Kullanıcıya ait çalışan süreçleri kapatma.
- Git commit veya push yapma.
- Gizli bilgileri kaynak koduna veya belgelere ekleme.

Test için başlattığın geçici süreçleri işlem sonunda kapat.

8082 portunun başlangıç ve bitiş durumunu raporla.

## 14. Son doğrulama

- Maven verify çalıştır.
- Flutter test çalıştır.
- Flutter analyze çalıştır.
- Mevcut testleri silme veya zayıflatma.
- Başarısız testleri gizleme.
- Test edilmeyen özellikleri başarılı olarak raporlama.

## 15. Sonuç raporu

Çalışma sonunda aşağıdaki bilgileri sun:

1. Sorunun tespit edilen kök nedeni.
2. Klavye kaynaklı ve yazılım kaynaklı sorunların ayrımı.
3. Yapılan frontend değişiklikleri.
4. Yapılan backend değişiklikleri.
5. Veritabanı doğrulama sonuçları.
6. Türkçe arama normalizasyonunun çalışma mantığı.
7. Etkilenen ekranlar.
8. Oluşturulan ve güncellenen dosyalar.
9. Backend test sonuçları.
10. Flutter test sonuçları.
11. Flutter analyze sonucu.
12. Regresyon testleri.
13. PDD arşivleme ve SHA-256 doğrulaması.
14. Android Türkçe klavye için gerekli manuel ayarlar.
15. Manuel kabul adımları.
16. Kalan eksiklikler.
17. Süreç ve port kontrolü.

Yalnızca prompt arşivleme ve teknik değerlendirme yaparak çalışmayı sonlandırma. Onaylanan kapsam içerisindeki gerekli geliştirmeleri gerçekleştir.

Manuel cihaz kabulü kullanıcı tarafından yapılacaktır.