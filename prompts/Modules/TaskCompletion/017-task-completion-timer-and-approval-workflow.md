# PDD-017 – Görev Tamamlama, Sayaç Yönetimi ve Yönetici Onay Akışının Düzeltilmesi

## 1. Proje bilgileri

- Proje: ELEVORA Mobile
- Proje dizini: `C:\Mobil\ELEVORA Mobile`
- Frontend: Flutter / Dart
- Backend: Spring Boot / Java 17
- Veritabanı: PostgreSQL 17
- Hedef platform: Android
- Geliştirme yaklaşımı: PDD

## 2. Prompt arşivleme

Herhangi bir kod değişikliğine başlamadan önce bu promptu eksiksiz ve değiştirmeden aşağıdaki dosyaya kaydet:

`prompts/Modules/TaskCompletion/017-task-completion-timer-and-approval-workflow.md`

- Prompt indeksini güncelle.
- Kaynak prompt ile arşivlenen promptun SHA-256 eşleşmesini doğrula.
- Önceki promptları değiştirme veya silme.
- Yeni teknik kararlar gerektiğinde PDD-017-A belgesinde ayrıca arşivlensin.
- Kullanıcı tarafından verilen kararlar değiştirilmeden saklansın.

## 3. Tespit edilen problem

Saha personeline bir görev atandıktan sonra personel görevi başlatabilmektedir.

Ancak personel görev kapsamında yapılması gereken işlemleri tamamladığında:

- Görevi bitirme işlemi gerçekleştirilemiyor veya gerekli işlem bulunmuyor.
- Görev yönetici onayına gönderilemiyor.
- Görev sayacı çalışmaya devam ediyor.
- Görev devam eden görev durumunda kalabiliyor.
- Görevin tamamlanma süreci sonuçlandırılamıyor.

Bu davranışların kesin teknik kök nedeni henüz doğrulanmamıştır.

Mevcut modüllerin yalnızca taslak kaydetme ve işlem özeti hazırlığına kadar geliştirilmiş olabileceğini dikkate al.

Eksik bir işlevi mevcut bir yazılım hatasıyla karıştırma.

## 4. Mevcut sistemin incelenmesi

Geliştirmeye başlamadan önce aşağıdaki PDD belgelerini ve bunlara ait ek karar belgelerini incele:

- PDD-008 – Ana Sayfa.
- PDD-009 – Görevlerim.
- PDD-010 – Görev Detayı.
- PDD-011 – Bakım İşlemi.
- PDD-012 – Arıza ve Servis İşlemi.
- PDD-013 – Fotoğraf ve Belge Yönetimi.
- PDD-014 – Malzeme ve Parça Yönetimi.
- PDD-015 – Eksik modüllerin tamamlanması.
- PDD-016 – Türkçe karakter ve arama desteği.

Özellikle aşağıdaki bileşenleri incele:

- Görev durumları ve durum geçişleri.
- Görev başlatma ve devam etme işlemleri.
- Sayaç bileşenleri.
- Görev işlem geçmişi.
- Bakım ve arıza formlarının hazır olma kontrolleri.
- İşlem özeti bağlantıları.
- Yönetici görev görüntüleme yetkileri.
- Onay işlemleri veri modeli.
- Bildirim veri modeli.
- Mevcut backend endpointleri.
- Frontend provider ve repository katmanları.

Sorunun kök nedenini belirle ve onaylanan kapsam içerisindeki eksik geliştirmeleri gerçekleştir.

## 5. Hedef görev yaşam döngüsü

Mevcut veritabanı durum değerlerini incele ve aşağıdaki iş akışını mevcut yapıya uyarlayarak uygula:

1. Görev oluşturuldu.
2. Saha personeline atandı.
3. Saha personeli görevi başlattı.
4. Görev devam ediyor.
5. Gerekirse göreve ara verildi.
6. Göreve devam edildi.
7. Saha personeli işlemlerini bitirdi.
8. Görev yönetici onayına gönderildi.
9. Yönetici görevi inceledi.
10. Yönetici onayladı veya revizyon istedi.
11. Onaylanan görev tamamlandı.

Mevcut durum değerleri aynı anlamı karşılıyorsa gereksiz yeni durum değerleri oluşturma.

Geçersiz durum geçişlerini backend seviyesinde engelle.

## 6. Görevi bitirme işlemi

Bakım, arıza ve servis görevlerinin tamamında saha personelinin görevini sonuçlandırabileceği işlev bulunmalıdır.

Mevcut işlem özeti ekranı veya özete geçiş mekanizmasını incele.

Mevcut tasarımla uyumlu olarak gerekli görev bitirme bağlantısını oluştur.

İşlem düğmesinin kullanıcıya gösterilen adı:

**Görevi Bitir ve Onaya Gönder**

Kullanıcı bu düğmeye bastığında:

- Mevcut form verileri kontrol edilsin.
- Kaydedilmemiş değişiklikler varsa güvenli şekilde ele alınsın.
- Backend hazır olma doğrulaması gerçekleştirilsin.
- Eksik zorunlu alanlar kullanıcıya açıkça gösterilsin.
- İşlem başarılıysa görev yönetici onayına gönderilsin.
- Görev sayacı durdurulsun.
- Görev işlem geçmişi oluşturulsun.
- Kullanıcıya başarılı işlem bildirimi gösterilsin.
- Görev Detayı ve Görevlerim ekranları güncellensin.

Yalnızca frontend üzerinde görev durumunu değiştirmek yeterli değildir.

Görev durumu ve çalışma süresi backend ve veritabanında kalıcı olarak güncellenmelidir.

## 7. İşlem özeti kapsamı

Mevcut sistemde ortak İşlem Özeti ekranı henüz geliştirilmemişse bunu raporla.

Görevi bitirme akışının çalışabilmesi için mevcut tasarımla uyumlu, gerekli asgari işlem doğrulama ve onay mekanizması oluşturulabilir.

Ancak kullanıcı tarafından henüz paylaşılmamış Stitch tasarımını tahmin ederek kapsamlı yeni bir İşlem Özeti ekranı tasarlama.

Nihai İşlem Özeti ekranının tasarımı daha sonra kullanıcı tarafından verilecektir.

Geçici doğrulama mekanizması sonraki ekranla bütünleşebilecek şekilde geliştirilmelidir.

## 8. Sayaç yönetimi

Görev süresinin hesaplanmasında backend tarafından saklanan zaman bilgileri esas alınmalıdır.

Sayaç yalnızca Flutter widget durumuna bağlı olmamalıdır.

Aşağıdaki davranışları sağla:

| Görev işlemi | Sayaç davranışı |
|---|---|
| Görev atandı | Çalışmaz |
| Görev başlatıldı | Başlar |
| Göreve ara verildi | Durur |
| Göreve devam edildi | Birikmiş süreden devam eder |
| Taslak kaydedildi | Mevcut çalışma durumunu korur |
| Onaya gönderildi | Durur |
| Yönetici onayı bekleniyor | Çalışmaz |
| Revizyon istendi | Otomatik başlamaz |
| Personel revizyona başladı | Birikmiş süreden devam eder |
| Görev tamamlandı | Çalışmaz |

Görev başlangıç zamanı, çalışma aralıkları, duraklatma zamanları ve birikmiş çalışma süresi mevcut veri modeline uygun biçimde yönetilmelidir.

Yönetici onayı için beklenen süre aktif çalışma süresine dahil edilmemelidir.

## 9. Sayaç kalıcılığı

Aşağıdaki durumlarda görev süresi kaybolmamalı veya hatalı biçimde yeniden başlamamalıdır:

- Uygulamanın kapatılması.
- Kullanıcının oturumdan çıkması.
- Telefonun yeniden başlatılması.
- Görev Detayı ekranından ayrılması.
- Fotoğraf ve belge ekranına geçilmesi.
- Malzeme ve parça ekranına geçilmesi.
- İnternet bağlantısının kesilmesi.
- Backend'in yeniden başlatılması.
- Uygulamanın yeniden açılması.

Backend tarafından doğrulanmış zaman bilgileri kullanılarak sayaç yeniden oluşturulmalıdır.

Flutter Timer nesnelerinin yaşam döngüsü doğru yönetilmeli ve gereksiz çalışan timer nesneleri temizlenmelidir.

Negatif süre, çift sayaç ve mükerrer çalışma aralığı oluşması engellenmelidir.

## 10. Birden fazla aktif görev

Önceden onaylanan iş kuralını koru.

Saha personeli aynı anda birden fazla aktif göreve sahip olabilir.

Bir görevin bitirilmesi veya duraklatılması diğer görevlerin sayaçlarını etkilememelidir.

Her görevin çalışma süresi bağımsız yönetilmelidir.

Kullanıcının bütün aktif görevlerini otomatik olarak kapatma veya durdurma.

## 11. Onaya gönderme doğrulamaları

Görev yönetici onayına gönderilmeden önce mevcut iş kurallarına uygun olarak kontrol edilmelidir:

- Görev ilgili personele atanmış olmalıdır.
- Görev aynı organizasyona ait olmalıdır.
- Görev düzenlenebilir durumda olmalıdır.
- Gerekli bakım veya arıza formu mevcut olmalıdır.
- Zorunlu kontrol maddeleri değerlendirilmiş olmalıdır.
- Gerekli açıklamalar tamamlanmış olmalıdır.
- Zorunlu kanıtlar mevcut olmalıdır.
- Mevcut güvenlik değerlendirmeleri geçerli olmalıdır.
- Bekleyen veya başarısız dosya yüklemeleri güvenli şekilde ele alınmalıdır.
- Malzeme ve parça kayıtlarının bütünlüğü korunmalıdır.

PDD-011, PDD-012, PDD-013 ve PDD-014 kapsamında onaylanmış kuralları değiştirme.

Her görev için fotoğraf, malzeme, imza veya belgeyi kendiliğinden zorunlu hale getirme.

Mevcut güvenlik kurallarına göre kısıtlayıcı öneriyle raporlanabilen görevlerin onaya gönderilmesini gereksiz yere engelleme.

## 12. Yönetici onayı bekleyen görev

Görev başarıyla gönderildiğinde mevcut görev durum modelindeki yönetici onayı bekleyen duruma geçmelidir.

Kullanıcıya Türkçe olarak:

**Yönetici Onayı Bekleniyor**

ifadesi gösterilmelidir.

Bu durumda:

- Sayaç çalışmamalıdır.
- Kaydedilen çalışma süresi görüntülenmelidir.
- Saha personeli gönderilen formu değiştirememelidir.
- Fotoğraf, belge, malzeme ve parça kayıtları mevcut düzenleme kurallarına göre korunmalıdır.
- Görev tekrar başlatılamamalıdır.
- Görev ikinci kez onaya gönderilememelidir.
- Görev tamamlanmış olarak gösterilmemelidir.

Gönderilen kayıtların yetkisiz biçimde değiştirilmesi backend seviyesinde engellenmelidir.

## 13. Yönetici tarafındaki onay mekanizması

Mevcut `onay_islemleri` veri modelini ve yönetici yetkilerini incele.

Saha personelinin gönderdiği görev için yönetici tarafından erişilebilen kalıcı bir onay kaydı oluşturulmalıdır.

Yönetici, kendi organizasyonundaki yetkili olduğu onay bekleyen görevleri görebilmelidir.

Mevcut yönetici ekranı ve yetkileri yeterliyse mevcut yapı kullanılmalıdır.

Henüz yönetici onay ekranı geliştirilmemişse:

- Backend onay akışını ve veri modelini hazırla.
- Onay bekleyen görevlerin sorgulanabilmesini sağla.
- Eksik yönetici ekranını açıkça raporla.
- Kullanıcıdan alınmamış Stitch tasarımını tahmin ederek kapsamlı yeni ekran oluşturma.

Yönetici onay ve revizyon endpointleri için mevcut yetki modelini incele.

Yeni yönetici yetkisi gerektiren veya daha önce onaylanmamış iş kurallarını uygulamadan önce kullanıcıya sun.

## 14. Yönetici onayı

Yetkili yönetici tarafından onaylanan görev:

- Tamamlandı durumuna geçmelidir.
- Onaylayan yönetici bilgisi kaydedilmelidir.
- Onay zamanı kaydedilmelidir.
- İşlem geçmişi oluşturulmalıdır.
- Saha personelinin görev listesinde güncellenmelidir.
- Kaydedilmiş aktif çalışma süresi değişmemelidir.

Yönetici onay zamanı ile saha personelinin işi bitirme zamanı birbirinden ayrı tutulmalıdır.

Şirket yöneticisinin kendisine atanmış görevleri kendisinin onaylayabilmesi konusu daha önce kesinleştirilmemiştir.

Kendi görevini onaylama yetkisini kendiliğinden ekleme.

Bu konuda açık teknik karar onayı al.

## 15. Revizyon işlemi

Mevcut onay modelinde revizyon mekanizması bulunuyorsa koru ve görev akışına bağla.

Revizyon istenmesi durumunda:

- Revizyon açıklaması zorunlu olmalıdır.
- Önceki işlem geçmişi korunmalıdır.
- Önceki çalışma süresi silinmemelidir.
- Sayaç otomatik başlamamalıdır.
- Personel revizyon işlemine başladığında sayaç devam etmelidir.
- Düzeltilen görev yeniden onaya gönderilebilmelidir.
- Önceki onay talepleri ve revizyon kayıtları korunmalıdır.

Mevcut iş kurallarında tanımlanmamış revizyon yetkileri veya düzenleme kapsamı varsa kullanıcı onayına sun.

## 16. Bildirim mekanizması

Mevcut `bildirimler` tablosunu ve bildirim servislerini incele.

Görev onaya gönderildiğinde yetkili yöneticiye uygulama içi bildirim oluşturulabilmelidir.

Görev onaylandığında veya revizyon istendiğinde ilgili saha personeline uygulama içi bildirim oluşturulabilmelidir.

Bildirim içeriği görev kimliği ve işlem türüyle ilişkilendirilmelidir.

Mükerrer bildirim oluşturulması engellenmelidir.

Mevcut bildirim altyapısı kullanılmalıdır.

Bu çalışma kapsamında:

- Firebase entegrasyonu yapma.
- WhatsApp entegrasyonu yapma.
- Harici e-posta veya SMS gönderme.
- CRM entegrasyonu gerçekleştirme.

Gerçek push bildirimi geliştirilmemişse çalışıyormuş gibi raporlama.

## 17. Backend API geliştirmesi

Mevcut endpointleri incele ve gereksiz tekrar oluşturma.

Gerekirse aşağıdaki işlemler için REST endpointleri geliştir:

- Görevi onaya gönderme.
- Onay bekleyen görevleri listeleme.
- Görev onay durumunu sorgulama.
- Yetkili yönetici tarafından görevi onaylama.
- Revizyon isteme.
- Revizyona başlama.

Endpoint isimleri mevcut proje API standartlarına uygun olmalıdır.

Her endpoint için:

- Request ve response DTO'ları.
- Service katmanı.
- Repository katmanı.
- Rol kontrolü.
- Organizasyon izolasyonu.
- Görev atama kontrolü.
- Durum geçişi doğrulaması.
- Hata yönetimi.
- İşlem geçmişi.

sağlanmalıdır.

## 18. Transaction ve eşzamanlılık

Görevin onaya gönderilmesi atomik bir işlem olmalıdır.

Aşağıdaki değişiklikler tutarlı şekilde gerçekleştirilmelidir:

- Aktif çalışma aralığının kapatılması.
- Birikmiş çalışma süresinin kaydedilmesi.
- Görev durumunun güncellenmesi.
- Onay kaydının oluşturulması.
- İşlem geçmişinin oluşturulması.
- Uygulama içi bildirim kaydının oluşturulması.

Herhangi bir zorunlu işlem başarısız olduğunda kısmi kayıt oluşmamalıdır.

Çift tıklama, ağ hatası nedeniyle yeniden gönderme ve eşzamanlı isteklerde mükerrer onay kaydı oluşmamalıdır.

Frontend, backend işlemi doğrulanmadan görevi başarıyla gönderilmiş olarak göstermemelidir.

Bağlantı kesintisi sonrası sunucudaki gerçek durum yeniden sorgulanmalıdır.

## 19. Veritabanı incelemesi

Özellikle aşağıdaki mevcut tabloları incele:

- `gorevler`
- `gorev_islem_gecmisi`
- `bakim_formlari`
- `ariza_mudahale_formlari`
- `onay_islemleri`
- `bildirimler`

Mevcut veri modelini mümkün olduğunca kullan.

Yeni migration gerekiyorsa:

- Mevcut son migration sürümünü doğrula.
- Gerekli tablo ve kolon değişikliklerini açıkla.
- Mevcut kayıtları koru.
- Önceki migration dosyalarını değiştirme.
- Önce izole PostgreSQL ortamında doğrula.

Yeni durum değerleri, veri modeli değişiklikleri veya mevcut verilerin dönüştürülmesi gerekiyorsa teknik karar onayı al.

Veritabanını sıfırlama.

## 20. Frontend ekranlarının güncellenmesi

Aşağıdaki ekranlarda görev durumlarının tutarlı gösterilmesini sağla:

- Ana Sayfa.
- Görevlerim.
- Görev Detayı.
- Bakım İşlemi.
- Arıza ve Servis İşlemi.
- Şirket yöneticisinin atanmış görevleri.
- Mevcut yönetici onay ve bildirim bileşenleri.

Görev onaya gönderildikten sonra devam eden görev sayısında kalmamalıdır.

Mevcut dashboard gruplandırma kurallarına göre onay bekleyen görevler bekleyen görev grubunda gösterilmelidir.

Yönetici onayı tamamlanmadan tamamlanan görev sayısına dahil edilmemelidir.

Mevcut renk paleti, navigasyon ve Stitch tasarımları korunmalıdır.

## 21. Güvenlik ve yetkilendirme

Aşağıdaki kuralları koru:

- FIELD_PERSONNEL yalnızca kendisine atanmış görevleri sonuçlandırabilir.
- Başka organizasyondaki görevlere erişilemez.
- Başka personelin görevi yetkisiz biçimde tamamlanamaz.
- Mevcut COMPANY_ADMIN saha işlemi yetkileri genişletilmez.
- PDD-011 ve PDD-012-B kapsamındaki yetki farklılıkları korunur.
- Yönetici onayı bekleyen görev yetkisiz biçimde değiştirilemez.
- Tamamlanan görev yeniden başlatılamaz.
- Frontend kontrolleri backend yetkilendirmesinin yerine geçmez.

## 22. Test senaryoları

En az aşağıdaki senaryoları doğrula:

1. Atanmış görevin başlatılması.
2. Sayacın doğru başlaması.
3. Göreve ara verilmesi.
4. Birikmiş süreden devam edilmesi.
5. Taslak kaydında sayacın korunması.
6. Eksik formun onaya gönderilememesi.
7. Geçerli bakım görevinin onaya gönderilmesi.
8. Geçerli arıza görevinin onaya gönderilmesi.
9. Geçerli servis görevinin onaya gönderilmesi.
10. Onaya gönderilen görevin sayacının durması.
11. Onay bekleme süresinin çalışma süresine eklenmemesi.
12. Uygulama yeniden açıldığında sürenin korunması.
13. Onay bekleyen görevin düzenlenememesi.
14. Çift tıklamada mükerrer onay oluşmaması.
15. Eşzamanlı gönderme isteklerinin güvenli işlenmesi.
16. Başarısız gönderme işleminde kısmi kayıt oluşmaması.
17. Başka personelin görevinin gönderilememesi.
18. Organizasyonlar arası erişimin engellenmesi.
19. Yönetici onayı sonrası görev durumunun güncellenmesi.
20. Revizyon sonrasında önceki çalışma süresinin korunması.
21. Birden fazla aktif görevin sayaçlarının bağımsız çalışması.
22. Tamamlanan görevin yeniden başlatılamaması.
23. Dashboard görev sayılarının doğru güncellenmesi.
24. Bildirimlerin mükerrer oluşmaması.
25. Önceki bakım, arıza, fotoğraf, malzeme ve Türkçe arama modüllerinin regresyon testleri.

Onaylanmamış veya henüz geliştirilemeyen işlevlere ait testleri başarılı olarak raporlama.

Zaman hesaplama testlerinde mümkün olduğunca kontrol edilebilir saat altyapısı kullan.

Gerçek zamanlı uzun bekleme gerektiren kırılgan testler oluşturma.

## 23. Yerel test verileri

Manuel kabul için gerekirse aşağıdaki yerel test görevlerini oluştur:

- `PDD-017-MAINTENANCE-TEST`
- `PDD-017-FAULT-TEST`
- `PDD-017-SERVICE-TEST`

Mevcut test görevlerini silme.

Test verileri tekrar çalıştırıldığında çoğalmamalıdır.

Üretim ortamına otomatik olarak yüklenmemelidir.

## 24. PDD dokümantasyonu

Aşağıdaki dizini oluştur:

`docs/modules/task-completion-workflow/`

Aşağıdaki belgeleri hazırla:

- `01-requirements.md`
- `02-root-cause-analysis.md`
- `03-task-state-machine.md`
- `04-timer-management.md`
- `05-business-rules.md`
- `06-api-contract.md`
- `07-database-mapping.md`
- `08-test-results.md`
- `09-manual-acceptance.md`
- `10-design-decisions.md`

Görev durum geçişlerini bir durum diyagramıyla belgele.

README, prompt indeksi, veri sözlüğü, ERD, API belgeleri ve gereksinim izlenebilirlik matrisini güncelle.

## 25. Çalışma sınırları

- CRM projesine müdahale etme.
- CRM veritabanına bağlanma.
- CRM entegrasyonu gerçekleştirme.
- Android emülatörünü otomatik başlatma.
- Emülatörde otomatik giriş, klavye veya dokunma işlemi gerçekleştirme.
- Selenium veya Appium cihaz testi çalıştırma.
- PostgreSQL servisini otomatik yeniden başlatma.
- Veritabanını sıfırlama.
- Önceki migration dosyalarını değiştirme.
- Kullanıcıya ait çalışan süreçleri kapatma.
- Git commit veya push yapma.
- Gizli bilgileri kaynak koduna veya belgelere ekleme.
- Mevcut güvenlik ve yetkilendirme kurallarını zayıflatma.

Testler için başlattığın geçici süreçleri işlem sonunda kapat.

8082 portunun başlangıç ve bitiş durumunu raporla.

## 26. Otomatik doğrulama

Geliştirme sonunda:

- Maven verify.
- Flutter test.
- Flutter analyze.
- Backend entegrasyon testleri.
- Flutter widget testleri.
- Regresyon testleri.
- Git diff kontrolü.

gerçekleştir.

Mevcut testleri silme veya doğrulamalarını zayıflatma.

## 27. Sonuç raporu

Çalışma sonunda aşağıdaki bilgileri raporla:

1. Sorunun gerçek kök nedeni.
2. Eksik geliştirme ile yazılım hatasının ayrımı.
3. Görev tamamlama mekanizması.
4. Sayaç yönetiminde yapılan değişiklikler.
5. Görev durum geçişleri.
6. Yönetici onayına gönderme işlemi.
7. Yönetici onay altyapısının durumu.
8. Revizyon mekanizmasının durumu.
9. Bildirim altyapısının durumu.
10. Oluşturulan ve güncellenen dosyalar.
11. Backend API endpointleri.
12. Veritabanı değişiklikleri.
13. Flyway migration durumu.
14. Backend test sonuçları.
15. Flutter test sonuçları.
16. Flutter analyze sonucu.
17. Regresyon testleri.
18. PDD arşivleme ve SHA-256 doğrulaması.
19. Manuel kabul adımları.
20. Kalan eksiklikler.
21. Kullanıcı onayı bekleyen kararlar.
22. Süreç ve port kontrolü.

## 28. Geliştirme talimatı

Yalnızca prompt arşivleme ve teknik inceleme yaparak çalışmayı sonlandırma.

Önceden onaylanmış iş kuralları kapsamında gerekli geliştirmeleri gerçekleştir.

Yeni ve onaylanmamış teknik kararlar için kullanıcıdan onay al.

Görevin onaya gönderilmesi, sayacın durması ve görev durumunun veritabanında kalıcı olarak güncellenmesi bu çalışmanın temel kabul kriterleridir.

Manuel Android cihaz kabulü kullanıcı tarafından gerçekleştirilecektir.