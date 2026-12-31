# PDD-012-A – Arıza ve Servis İş Kuralları ve Teknik Karar Onayları

Aşağıdaki kararları onaylıyorum. PDD-012 geliştirmesine bu kurallar doğrultusunda devam et.

## 1. Gerçekleştirilemedi kontrol sonucu

Gerçekleştirilemedi seçeneğinin ayrı bir kontrol sonucu olarak eklenmesini onaylıyorum.

Bu sonuç zorunlu güvenlik kontrolleri dahil olmak üzere gerçekleştirilemeyen bütün kontrol maddelerinde kullanılabilmelidir.

Aşağıdaki kuralları uygula:

- Gerçekleştirilemedi sonucu seçildiğinde gerekçe zorunlu olsun.
- Gerçekleştirilemedi ve Uygulanamaz sonuçları birbirinden ayrı tutulsun.
- Gerçekleştirilemedi sonucu başarılı kontrol olarak değerlendirilmesin.
- Bu sonuç bulunduğu sürece Kullanıma açılması öneriliyor seçeneğine izin verilmesin.
- Giderilmemiş kritik güvenlik uygunsuzluğu varsa yalnızca Kullanım dışı kalması öneriliyor seçilebilsin.
- Diğer durumlarda mevcut güvenlik kurallarına göre Kullanım dışı kalması öneriliyor veya Yetkili değerlendirmesi gerekli seçenekleri kullanılabilsin.
- Gerekli açıklamalar ve takip bilgileri kaydedildiğinde işlem özeti hazırlığına izin verilsin.
- Gerçekleştirilemedi sonucu, gerekli gerekçeler girildiğinde formun kayıt ilerlemesine dahil edilebilsin. Ancak başarılı teknik kontrol olarak sayılmasın.
- Kontrol sonuçlarının değişiklik geçmişi korunsun.
- Frontend ve backend doğrulamaları tutarlı olsun.

Teknisyen gerçekleştiremediği bir kontrolü başarılı veya uygulanamaz olarak işaretlemeye zorlanmamalıdır.

Servis raporunun hazırlanması, asansörün güvenli olduğu veya arızanın giderildiği anlamına gelmemelidir.

## 2. Güvenlik kontrolü sınıflandırması

Kontrol listesi maddelerine güvenlik sınıflandırması eklenmesini onaylıyorum.

Ancak sınıflandırma yapılmamış bir madde ile güvenlik kontrolü olmadığı açıkça belirlenmiş bir madde birbirinden ayırt edilebilmelidir.

Bu nedenle üç mantıksal durumu destekle:

- Güvenlik kontrolü.
- Güvenlik kontrolü değil.
- Henüz sınıflandırılmadı.

Mevcut veri modeline uygun teknik gösterimi seç ve gerekçesini dokümante et.

Aşağıdaki kuralları uygula:

- Teknisyen güvenlik sınıflandırmasını değiştiremesin.
- Sınıflandırma yetkisi şirket yöneticisine veya yetkili kontrol listesi yönetim sürecine ait olsun.
- Mevcut kontrol maddeleri doğrulanmadan otomatik olarak güvenlik kontrolü değil şeklinde sınıflandırılmasın.
- Güvenlik sınıflandırması eksik kontrol listelerinde Kullanıma açılması öneriliyor seçeneği engellensin.
- Başarısız veya gerçekleştirilememiş zorunlu güvenlik kontrollerinde kullanıma açma önerisine izin verilmesin.
- Güvenlik sınıflandırması eksik olduğunda taslak kaydetme engellenmesin.
- Gerekli açıklamalar ve kısıtlayıcı güvenlik değerlendirmesiyle rapor hazırlığı yapılabilsin.
- Uygulama otomatik güvenlik sertifikası veya resmi uygunluk kararı üretmesin.

Kontrol listesi yönetim ekranı daha sonra geliştirilecektir. Şu aşamada yeni bir yönetim ekranı oluşturma.

Mevcut bakım modülünün güvenlik kurallarını zayıflatma. Ortak veri modeli değişikliklerinin bakım modülüne etkisini regresyon testleriyle doğrula.

## 3. Veritabanı değişiklikleri

V5 Flyway migration kapsamında aşağıdaki alanların nullable yapılmasını onaylıyorum:

- `ariza_mudahale_formlari.crm_destek_id`
- `gorevler.crm_gorev_id`

ELEVORA Mobile şu anda CRM uygulamasından bağımsız çalışmaktadır.

Bu nedenle yerel görevler ve arıza formları CRM kimliği bulunmadan oluşturulabilmelidir.

Aşağıdaki kuralları koru:

- Sahte CRM kimliği üretme.
- Mevcut kayıtları silme.
- Mevcut CRM kimliklerini değiştirme.
- Önceki migration dosyalarını değiştirme.
- Yerel kayıtları kendi birincil anahtarlarıyla yönet.
- Organizasyon izolasyonunu koru.
- Foreign key, UNIQUE, CHECK ve indeks kurallarını incele.
- CRM kimliği bulunan kayıtların benzersizlik kurallarını koru.
- CRM kimliği bulunmayan birden fazla bağımsız yerel kaydın oluşturulabilmesini doğrula.
- Gelecekteki CRM entegrasyonuna uygunluğu koru.
- CRM web uygulamasına veya CRM veritabanına müdahale etme.

Migration işlemini önce izole test veritabanında doğrula.

ERD, veri sözlüğü, migration belgeleri ve gereksinim izlenebilirlik matrisini güncelle.

## 4. Ortak Flutter bileşenleri

Bakım İşlemi ekranındaki uygun kart ve geçen süre bileşenlerinin ortak widget dosyalarına taşınmasını onaylıyorum.

Amaç kod tekrarını azaltmak ve bakım ile arıza ekranlarının tasarım bütünlüğünü korumaktır.

Aşağıdaki kuralları uygula:

- Mevcut bakım ekranının görünümünü bozma.
- Mevcut işlevleri değiştirme.
- Geçen süre hesaplamasını değiştirme.
- Timer yaşam döngüsünü ve kaynak temizliğini koru.
- Mevcut navigasyon davranışını koru.
- Gereksiz kapsamlı refactoring yapma.
- Yalnızca gerçekten ortak kullanılabilecek bileşenleri ayır.
- Bakım ve arıza ekranlarının regresyon testlerini çalıştır.

## 5. Ek test senaryoları

PDD-012 kapsamındaki testlere aşağıdaki senaryoları ekle:

- Gerçekleştirilemedi sonucunda gerekçe zorunluluğu.
- Gerçekleştirilemedi sonucunun başarılı kontrol olarak sayılmaması.
- Gerçekleştirilemedi sonucunda kullanıma açma önerisinin reddedilmesi.
- Zorunlu güvenlik kontrolü gerçekleştirilemediğinde gerekçeli rapor hazırlığı.
- Güvenlik sınıflandırması eksik maddelerde kullanıma açma önerisinin engellenmesi.
- Teknisyenin güvenlik sınıflandırmasını değiştirememesi.
- CRM kimliği olmadan yerel görev oluşturulması.
- CRM kimliği olmadan arıza formu oluşturulması.
- Birden fazla bağımsız yerel kaydın veri bütünlüğü.
- Mevcut CRM kimlikli kayıtların korunması.
- Ortak widget değişikliklerinden sonra bakım ekranının mevcut davranışlarının korunması.

## 6. PDD arşivleme

Bu karar metninin tamamını değiştirmeden aşağıdaki dosyada arşivle:

`prompts/Modules/FaultService/012-A-fault-service-business-rule-decisions.md`

Prompt indeksini güncelle.

Orijinal PDD-012 promptunu değiştirme.

Onaylanan kararları ilgili iş kuralları, tasarım kararları, veritabanı ve test belgelerine ekle.

## 7. Geliştirmeye devam et

PDD-012 geliştirmesine bu onaylar doğrultusunda devam et.

Mevcut test ve süreç yönetimi kurallarını koru.

- Emülatörü otomatik başlatma.
- Emülatörde otomatik giriş veya kullanıcı etkileşimi gerçekleştirme.
- Mevcut unit, widget ve backend entegrasyon testlerini çalıştır.
- Kendi başlattığın geçici süreçleri işlem sonunda kapat.
- 8082 portunun durumunu kontrol et.
- CRM uygulamasına müdahale etme.
- Git commit veya push gerçekleştirme.

Geliştirme tamamlandığında ayrıntılı sonuç raporunu sun.