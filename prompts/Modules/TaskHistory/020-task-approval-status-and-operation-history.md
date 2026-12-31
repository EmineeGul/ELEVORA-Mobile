# PDD-020 – Görev Onay Durumu ve İşlem Geçmişi Modülü

## 1. Proje bağlamı

ELEVORA Mobile – Asansör Bakım ve Teknik Servis Yönetimi projesinin on birinci ekranı olan Görev Onay Durumu ve İşlem Geçmişi modülünü geliştir.

- Proje dizini: `C:\Mobil\ELEVORA Mobile`
- Frontend: Flutter ve Dart
- Backend: Java 17 ve Spring Boot
- Veritabanı: PostgreSQL 17
- Migration yönetimi: Flyway
- Mimari: Mevcut katmanlı mimari
- Geliştirme yaklaşımı: Prompt Driven Development (PDD)

Paylaştığım ekran görselini tasarım referansı olarak kullan. Görselde bulunan örnek görevleri, müşteri isimlerini, tarihleri, istatistikleri ve diğer örnek verileri sabit kodlama.

Bütün işlevleri gerçek backend ve veritabanı kayıtlarıyla ilişkilendir.

## 2. Zorunlu PDD prompt arşivleme

Herhangi bir geliştirmeye başlamadan önce bu promptun tamamını, hiçbir cümlesini değiştirmeden aşağıdaki dosyaya kaydet:

`prompts/Modules/TaskHistory/020-task-approval-status-and-operation-history.md`

- Prompt indeksini güncelle.
- Kaynak prompt ile arşivlenen dosyanın SHA-256 değerlerini karşılaştır.
- Önceki PDD promptlarını değiştirme.
- Teknik kararları ve kullanıcı onaylarını PDD-020-A olarak ayrı dosyada arşivle.
- Sonraki revizyonları PDD-020-R01, R02 şeklinde ayrı dosyalarda sakla.
- Stitch tasarım promptunu oluşturma, tahmin etme veya arşivleme. Kullanıcı daha sonra sağlayacaktır.
- Paylaşılan görselin tasarım referansı olarak kullanıldığını belgele.

## 3. Mevcut sistemin incelenmesi

Geliştirmeden önce aşağıdaki modülleri ve ilişkilerini ayrıntılı incele:

- PDD-008: Ana Sayfa
- PDD-009: Görevlerim
- PDD-010: Görev Detayı
- PDD-011: Bakım İşlemi
- PDD-012: Arıza ve Servis İşlemi
- PDD-013: Fotoğraf ve Belge Yönetimi
- PDD-014: Malzeme ve Parça Yönetimi
- PDD-016: Türkçe Karakter ve Arama Desteği
- PDD-017: Görev Tamamlama, Sayaç ve Yönetici Onay Akışı
- PDD-017-R01: Görevi Bitir İşlemi
- PDD-018: İşlem Özeti ve Servis Raporu
- PDD-019: Müşteri İmzası ve Teslim Onayı
- PDD-019-R01: Nihai Doğrulama

PDD-019'un nihai geliştirme ve test durumunu kontrol et. Önceki modülde doğrulanmamış veya eksik kalan işlevleri tamamlanmış varsayma.

PDD-020 için engel oluşturan önceki modül eksikliklerini tespit edersen kullanıcıya bildir.

Mevcut görev yaşam döngüsü, yönetici onayları, revizyon kayıtları, değişmez gönderim içerikleri, servis raporları, müşteri imzaları ve işlem geçmişi altyapısını incele.

Aynı işlevleri gerçekleştiren ikinci bir sistem oluşturma.

## 4. Modülün amacı

Saha teknisyeninin aşağıdaki işlemleri tek ekran üzerinden gerçekleştirmesini sağla:

- Yönetici onayı bekleyen görevlerini görüntüleme.
- Düzeltme istenen görevlerini görüntüleme.
- Yönetici tarafından onaylanan görevlerini görüntüleme.
- İptal edilen görevlerini inceleme.
- Yönetici değerlendirmelerini okuma.
- Düzeltme istenen görevlerin ilgili işlem ekranlarına dönme.
- Gerekli düzeltmeleri yaparak tekrar onaya gönderme.
- Geçmiş servis raporlarını görüntüleme.
- Yetkili olduğu servis raporlarını PDF olarak indirme.
- Müşteri teslim ve imza durumlarını inceleme.
- Görev işlem geçmişini kronolojik olarak görüntüleme.
- Görevlerini arama, filtreleme ve sıralama.

Bu ekran yönetici onay paneli değildir.

Teknisyenin kendi görevini yönetici adına onaylamasına, reddetmesine veya tamamlandı olarak işaretlemesine izin verme.

## 5. Tasarım bütünlüğü

Paylaşılan görseli temel alarak mevcut ELEVORA Mobile tasarım dilini koru.

Kurumsal renkler:

- Ana renk: #102D4F
- İkincil renk: #008F91
- Ana arka plan: #F5F7FA
- Kart arka planı: #FFFFFF
- Ana metin: #102D4F
- İkincil metin: #64748B
- Kenarlık: #E2E8F0
- Başarılı işlem: #16A34A
- Uyarı: #D97706
- Hata: #DC2626
- Bilgilendirme: #2563EB

Görev durumları:

- Onay Bekliyor: Mavi
- Düzeltme İstendi: Turuncu
- Tamamlandı: Yeşil
- İptal Edildi: Gri

Durumları yalnızca renklerle ifade etme. Açıklayıcı metinler ve uygun ikonlar kullan.

Mevcut yazı tipi, kart yapısı, ikonlar, boşluk sistemi ve köşe yuvarlaklıkları korunmalıdır.

## 6. Mobil ekran yerleşimi

390 × 844 mantıksal piksel referans boyutunu temel al.

Ekran aşağıdaki bölümlerden oluşmalıdır:

1. Sabit üst uygulama çubuğu.
2. Sayfa başlığı ve açıklaması.
3. Görev onay istatistikleri.
4. Düzeltme bekleyen görev uyarısı.
5. Arama ve filtreleme alanı.
6. Görev durumu sekmeleri.
7. Sonuç sayısı ve sıralama.
8. Görev geçmişi kartları.
9. Açılabilir işlem geçmişi.
10. Yönetici değerlendirme geçmişi.
11. Servis raporu bilgileri.
12. Müşteri teslim ve imza bilgileri.
13. Bilgilendirme alanı.
14. Sabit alt navigasyon çubuğu.

Ana içerik dikey olarak kaydırılabilir olmalıdır.

Her görev durumu için ayrı ana ekran oluşturma.

## 7. Üst uygulama çubuğu

Mevcut AppBar bileşenini kullan.

- Sol tarafta geri dönüş oku.
- Orta bölümde Görev Onayları başlığı.
- Sağ tarafta bildirim ikonu.

Geri dönüş oku Görevlerim ekranına yönlendirmelidir.

Okunmamış bildirim sayısı yalnızca mevcut backend tarafından sağlanıyorsa gösterilmelidir.

Sahte bildirim sayısı oluşturma.

## 8. Sayfa başlığı

Başlık:

“Onay ve İşlem Geçmişi”

Açıklama:

“Gönderdiğiniz görevlerin onay durumunu ve geçmiş servis kayıtlarınızı takip edin.”

Mevcut kurumsal tipografiyi kullan.

## 9. Görev onay istatistikleri

İki sütunlu dört istatistik kartı oluştur:

- Toplam Kayıt
- Onay Bekleyen
- Düzeltme İstenen
- Tamamlanan

İstatistikleri backend üzerinden gerçek görev kayıtlarından hesapla.

Yalnızca kullanıcının yetkili olduğu kendi görevleri hesaba katılmalıdır.

Bir görevin birden fazla gönderim veya revizyon kaydı bulunması istatistiklerde aynı görevin birden fazla sayılmasına neden olmamalıdır.

İptal edilen görevleri tamamlanan görev sayısına dahil etme.

Toplam kayıt sayısına hangi görev durumlarının dahil edileceğini teknik karar olarak kullanıcı onayına sun.

İstatistiklerin yalnızca yüklenen sayfadaki görevlerden hesaplanmasını engelle.

Kartlara dokunulduğunda ilgili durum filtresi etkinleşmelidir.

## 10. Düzeltme bekleyen görev uyarısı

Düzeltme istenen görev bulunuyorsa açık turuncu arka planlı uyarı kartı göster.

Başlık gerçek görev sayısına göre dinamik oluşturulmalıdır.

Örnek:

“2 Görev İçin Düzeltme İstendi”

Açıklama:

“Yöneticinizin değerlendirmelerini inceleyerek gerekli düzeltmeleri tamamlayınız.”

“Düzeltmeleri Gör” bağlantısı ilgili görev filtresini etkinleştirmelidir.

Düzeltme bekleyen görev yoksa kart gösterilmemelidir.

## 11. Arama alanı

Mevcut Görevlerim ekranındaki arama bileşenini yeniden kullan.

Yer tutucu:

“Görev, müşteri veya rapor ara...”

Aşağıdaki gerçek bilgiler üzerinden arama yapılabilmelidir:

- Görev numarası
- Servis raporu numarası
- Müşteri adı
- Bina adı
- Asansör adı veya kodu
- Görev türü

PDD-016 kapsamında geliştirilen Türkçe karakter desteğini koru.

Türkçe karakterler, büyük-küçük harf farklılıkları ve desteklenen Unicode normalizasyonu doğru çalışmalıdır.

Mevcut bağımsız mobil veritabanında müşteri veya asansör adı bulunmuyorsa sahte isim oluşturma. Mevcut gerçek kimlikler üzerinden desteklenen arama davranışını uygula ve sınırlılığı belgele.

Arama yalnızca ekrana yüklenmiş kayıtlar üzerinde çalışmamalıdır. Backend tarafında bütün yetkili kayıtlar üzerinden gerçekleştirilmelidir.

Gereksiz API çağrılarını önlemek için mevcut debounce yaklaşımını kullan veya uygun bir çözüm öner.

## 12. Görev durumu sekmeleri

Yatay kaydırılabilir sekmeler oluştur:

- Tümü
- Onay Bekleyen
- Düzeltme İstenen
- Tamamlanan

Sekmelerde gerçek kayıt sayıları gösterilmelidir.

Varsayılan sekme Tümü olmalıdır.

Aktif sekmede lacivert arka plan ve beyaz metin kullan.

İptal edilen görevler filtreleme alanından erişilebilir olmalıdır.

Sekmeler, istatistik kartları ve filtreleme penceresindeki durum seçimi aynı filtre durumunu kullanmalıdır.

Birbiriyle çelişen filtre durumları oluşturma.

## 13. Filtreleme penceresi

Filtre ikonuna dokunulduğunda ModalBottomSheet açılmalıdır.

Tarih seçenekleri:

- Bugün
- Son 7 Gün
- Son 30 Gün
- Bu Ay
- Özel Tarih Aralığı

Görev türleri:

- Tümü
- Periyodik Bakım
- Arıza Müdahalesi
- Servis Kontrolü

Görev durumları:

- Onay Bekliyor
- Düzeltme İstendi
- Tamamlandı
- İptal Edildi

Diğer filtreler:

- Müşteri
- Asansör
- Müşteri imza durumu

Alt işlemler:

- Filtreleri Temizle
- Filtreleri Uygula

Tarih aralığının başlangıç ve bitiş doğrulamasını yap.

Tarih filtresinin görev tarihi, son gönderim tarihi veya son işlem tarihi üzerinden uygulanmasına ilişkin teknik önerini kullanıcı onayına sun.

Organizasyonun mevcut saat dilimi yaklaşımını koru.

Müşteri ve asansör filtreleri gerçek verilerden oluşturulmalıdır.

## 14. Sıralama ve sayfalama

Aşağıdaki sıralamaları destekle:

- En yeni işlem
- En eski işlem
- Son güncelleme
- Önceliğe göre

Varsayılan sıralama En Yeni olmalıdır.

Sonuç sayısını gerçek backend verisinden göster.

Örnek:

“24 kayıt bulundu”

Backend tarafında sayfalama uygula veya mevcut sayfalama altyapısını yeniden kullan.

Aynı tarih ve saat değerine sahip kayıtlar için kararlı ikincil sıralama kullan.

Sayfa değişimlerinde aynı görevin tekrar gösterilmesini veya kayıt atlanmasını önle.

Bütün geçmiş görevleri tek istekte sınırsız şekilde yükleme.

## 15. Ortak görev geçmişi kartı

Görevlerim ekranındaki mevcut görev kartı bileşenlerini uygun ölçüde yeniden kullan.

Kartlarda aşağıdaki gerçek bilgiler gösterilebilmelidir:

- Görev türü
- Görev numarası
- Müşteri
- Bina
- Asansör
- Atanmış teknisyen
- Servis raporu numarası
- Görev tarihi
- Son gönderim tarihi
- Çalışma süresi
- Müşteri imza durumu
- Yönetici onay durumu
- Görev durumu

Bulunmayan verileri uydurma.

Ayrıntılı alanları açılır kapanır bileşenlerle göster.

## 16. Yönetici onayı bekleyen görev kartı

Onay bekleyen görevlerde mavi durum etiketi kullan.

Dört aşamalı ilerleme göstergesini mevcut modüllerden yeniden kullan:

1. İşlem
2. Rapor
3. İmza
4. Onay

Her aşamanın durumu gerçek kayıtlar üzerinden belirlenmelidir.

Gerekçeli imzasız gönderim yapılmışsa imza aşamasını müşteri imzası alınmış gibi gösterme.

Bilgilendirme metni:

“Görev yönetici değerlendirmesini bekliyor.”

İşlem bağlantıları:

- Görev Detayı
- Raporu Gör
- İşlem Geçmişi

Onay bekleyen görevlerde teknik kayıtların yetkisiz düzenlenmesini engelle.

Görevi doğrudan tamamlayan veya yönetici adına onaylayan buton oluşturma.

## 17. Düzeltme istenen görev kartı

Turuncu durum etiketi ve uygun görsel vurgu kullan.

Kartta aşağıdaki bilgiler bulunmalıdır:

- İlk gönderim tarihi
- Son gönderim tarihi
- Yönetici değerlendirme tarihi
- Değerlendirmeyi yapan yetkili
- Yönetici açıklaması
- İlgili rapor sürümü
- Düzeltme istenen bölümler

“Yönetici Düzeltme Talebi” başlıklı ayrı bir değerlendirme alanı oluştur.

Mevcut backend yapılandırılmış düzeltme alanlarını desteklemiyorsa yönetici açıklamasından otomatik olarak sahte düzeltme kategorileri üretme.

Yapılandırılmış düzeltme alanları için gerekli veri modeli değişikliğini ayrı teknik karar olarak sun.

Kartın ana işlemi:

“Düzeltmeleri Yap”

İkincil bağlantı:

“Değerlendirmeyi Gör”

Yönetici açıklaması teknisyen tarafından değiştirilememeli veya silinememelidir.

## 18. Düzeltme ve yeniden gönderim akışı

PDD-017 kapsamında geliştirilen mevcut revizyon başlatma mekanizmasını kullan.

Hedef akış:

Yönetici Düzeltme Talebi → Değerlendirmeyi İncele → Revizyonu Başlat → İlgili Teknik İşlem Ekranı → Servis Raporunu Doğrula → Gerekirse Yeniden İmza Al → Yönetici Onayına Gönder

Düzeltmeleri Yap butonuna dokunulması, mevcut iş kurallarını atlayarak görevi doğrudan düzenlenebilir hale getirmemelidir.

Revizyon başlatılmadan önce mevcut açık kullanıcı onayı ve backend doğrulaması korunmalıdır.

Mevcut `/revision/start` mekanizmasını yeniden kullan.

Görev türüne ve mevcut yetkilere göre kullanıcıyı ilgili bakım, arıza, servis, malzeme veya rapor ekranına yönlendir.

Bu ekran içerisinde teknik işlem formlarını yeniden oluşturma.

## 19. Revizyon sırasında rapor ve imza bütünlüğü

PDD-018 ve PDD-019 kurallarını koru.

- Önceki rapor sürümleri korunmalıdır.
- Önceki gönderimler korunmalıdır.
- Yönetici değerlendirmeleri değiştirilememelidir.
- İmzalanmış rapor içeriği değişirse önceki imza güncel rapor için geçersiz olmalıdır.
- Gerekli durumda yeniden müşteri imzası alınmalıdır.
- Geçerli gerekçeli imzasız gönderim politikası korunmalıdır.
- Sayacın önceki çalışma süreleri korunmalıdır.
- Yeniden gönderim yeni değerlendirme kaydı oluşturmalıdır.

Teknisyenin düzeltmeleri kaydetmesi görevi otomatik olarak tamamlamamalıdır.

Yeniden gönderilen görev Yönetici Onayı Bekleniyor durumuna geçmelidir.

## 20. Onaylanan görev kartı

Tamamlanan görevlerde yeşil durum etiketi kullan.

Aşağıdaki gerçek bilgileri göster:

- Görev numarası
- Görev türü
- Servis raporu
- Çalışma süresi
- Müşteri imza durumu
- Yönetici onay durumu
- Onaylayan yönetici
- Onay tarihi ve saati

Bilgilendirme metni:

“Görev yetkili yönetici tarafından onaylandı.”

Bu metin yalnızca gerçekten yönetici onayı bulunan görevlerde kullanılmalıdır.

Geçmiş sistemden gelen tamamlanmış fakat yönetici onay kaydı bulunmayan görevler için sahte onaylayan kişi veya onay tarihi oluşturma.

İşlem bağlantıları:

- Görev Detayı
- Raporu Gör
- PDF İndir
- İşlem Geçmişi

Tamamlanan görevler salt okunur olmalıdır.

Düzenle, Sil veya Görevi Yeniden Başlat butonları ekleme.

Gerekçeli imzasız tamamlanan görevlerde imza aşamasını imzalanmış olarak gösterme.

## 21. İptal edilen görev kartı

İptal edilen görevler için gri durum etiketi kullan.

Mevcut kayıtlarda bulunması durumunda aşağıdaki bilgileri göster:

- Görev numarası
- Görev türü
- Müşteri
- Asansör
- İptal tarihi
- İptal nedeni
- İptal eden yetkili

İptal edilen görevler tamamlanan görev sayısına dahil edilmemelidir.

Teknisyen iptal edilen görevi yeniden etkinleştirememeli veya düzenleyememelidir.

## 22. Kronolojik işlem geçmişi

Her görev kartında açılabilir İşlem Geçmişi bölümü oluştur.

Mevcut `gorev_islem_gecmisi` tablosunu ve ilgili gerçek olay kayıtlarını incele.

Desteklenen olaylar mevcut veri kaynaklarına göre aşağıdakileri kapsamalıdır:

- Görev atandı.
- Görev başlatıldı.
- Göreve ara verildi.
- Göreve devam edildi.
- Arıza tespit edildi.
- Teknik müdahale kaydedildi.
- Kontrol listesi güncellendi.
- Malzeme kullanıldı.
- Parça değiştirildi.
- Fotoğraf veya belge eklendi.
- Teknik işlem kayıtları tamamlandı.
- Servis raporu hazırlandı.
- Teknisyen beyanı kaydedildi.
- Müşteri imzası alındı.
- İmza alınamama gerekçesi kaydedildi.
- Yönetici onayına gönderildi.
- Düzeltme istendi.
- Revizyon başlatıldı.
- Yeniden onaya gönderildi.
- Yönetici tarafından onaylandı.
- Görev iptal edildi.

Yalnızca gerçek ve doğrulanabilir olayları göster.

Her olay için mümkün olduğunda:

- Olay türü
- Tarih ve saat
- İşlemi gerçekleştiren kişi
- Açıklama
- İlgili rapor veya gönderim sürümü

gösterilmelidir.

Gerçek olay kaydı bulunmayan geçmiş işlemler için tahmini zaman çizelgesi oluşturma.

Birden fazla kaynaktan gelen aynı olayı mükerrer gösterme.

## 23. Zaman çizelgesi tasarımı

İnce dikey bağlantı çizgisi kullan.

Tamamlanan olaylar turkuaz veya yeşil, bekleyen durumlar mavi veya gri, düzeltme talepleri turuncu ile ifade edilebilir.

Geçmiş olayları kronolojik olarak sırala.

Bekleyen yönetici onayı gibi henüz gerçekleşmemiş durumları geçmiş olay gibi kaydetme. Bunları ayrı bir güncel durum bilgisi olarak göster.

İşlem geçmişi salt okunur olmalıdır.

Teknisyen geçmiş olayları silememeli veya değiştirememelidir.

Uzun geçmişlerde performansı korumak için ihtiyaç halinde sayfalama veya aşamalı yükleme kullan.

## 24. Yönetici değerlendirme geçmişi

Her görev için açılabilir Değerlendirme Geçmişi bölümü oluştur.

Mevcut `onay_islemleri` tablosunu ve PDD-017 kapsamında geliştirilen değişmez gönderim kayıtlarını kullan.

Bir görevin birden fazla değerlendirmeden geçmesini destekle.

Her değerlendirmede mevcut gerçek bilgilerden aşağıdakileri göster:

- İlk gönderim
- Düzeltme talebi
- Yönetici açıklaması
- Revizyon başlangıcı
- Yeniden gönderim
- Yönetici onayı
- İşlemi gerçekleştiren kişi
- Tarih ve saat
- İlgili rapor sürümü
- İlgili gönderim sürümü

Yeni değerlendirmeler eski değerlendirmelerin üzerine yazılmamalıdır.

Değerlendirme geçmişi kronolojik ve salt okunur olmalıdır.

## 25. Servis raporu bilgileri

Görev kartlarında açılabilir Servis Raporu bölümü oluştur.

PDD-018 kapsamında geliştirilen rapor altyapısını kullan.

Gösterilecek bilgiler:

- Rapor numarası
- Rapor türü
- Hazırlayan personel
- Rapor sürümü
- Oluşturulma tarihi
- Teknik değerlendirme
- Müşteri imza durumu
- Yönetici onay durumu

Raporun gerçek durumunu göster:

- Taslak
- İmzaya Hazır
- İmzalandı
- Onay Bekliyor
- Düzeltme İstendi
- Onaylandı

Bu durumları mevcut backend verilerinden türet.

Birbiriyle çelişen ikinci bir rapor durum sistemi oluşturma.

Raporu Görüntüle bağlantısı mevcut PDD-018 rapor görüntüleme altyapısını kullanmalıdır.

## 26. Geçmiş rapor sürümlerinin görüntülenmesi

Görev geçmişinde yalnızca güncel servis raporunun gösterilmesiyle yetinme.

Mevcut değişmez gönderim kayıtları üzerinden önceki gönderimlere ait raporların görüntülenmesini destekle.

Kullanıcı geçmiş değerlendirmeyi seçtiğinde o değerlendirmeye ait rapor içeriğini görebilmelidir.

Geçmiş rapor yerine güncel taslak içeriğini gösterme.

Geçmiş raporların düzenlenmesine izin verme.

Eski görevlerde değişmez rapor içeriği bulunmuyorsa bu sınırlılığı açıkça belirt. Güncel raporu geçmiş rapor olarak sunma.

## 27. PDF rapor üretimi ve indirme

Bu modülde servis raporlarının gerçek PDF olarak indirilebilmesi için mevcut altyapıyı incele.

PDD-018 kapsamında yalnızca rapor ön izlemesi geliştirilmişse bunu PDF üretimi tamamlanmış olarak kabul etme.

Mevcut backend PDF bağımlılıklarını ve PDD-013 kapsamında geliştirilen PDF doğrulama altyapısını değerlendir.

PDF üretimi için aşağıdaki teknik seçenekleri kullanıcı onayına sun:

- Mevcut PDF kütüphanesinin yeniden kullanılması.
- Gerekli olması durumunda uygun yeni PDF kütüphanesi.
- PDF'nin backend üzerinde üretilmesi.
- Değişmez gönderim içeriğinden rapor oluşturulması.
- Üretilen PDF'nin saklanması veya yetkili istek sırasında oluşturulması.

Kullanıcı onayı olmadan yeni PDF bağımlılığı ekleme.

PDF içeriğinde gerçek kayıtlar bulunmalıdır:

- Şirket bilgileri
- Görev bilgileri
- Servis raporu numarası ve sürümü
- Teknik işlem özeti
- Kontrol ve test sonuçları
- Malzeme ve parça bilgileri
- Teknik değerlendirme
- Teknisyen beyanı
- Müşteri teslim durumu
- Yönetici değerlendirme durumu
- Rapor oluşturulma tarihi

Türkçe karakterleri destekleyen uygun font kullan.

Çok sayfalı raporlarda taşma, kesilme ve okunamayan metin sorunlarını engelle.

## 28. PDF durum doğruluğu

PDF çıktısında gerçek yönetici onay durumunu açıkça belirt.

Onaylanmamış raporlar onaylanmış belge gibi gösterilmemelidir.

Gerekli durumlarda aşağıdaki ifadeleri kullan:

- Yönetici Onayı Bekleniyor
- Düzeltme İstendi
- Yönetici Tarafından Onaylandı
- Müşteri İmzası Alınamadı

Geçmiş rapor PDF'si oluşturulurken ilgili rapor ve gönderim sürümünün gerçek içeriğini kullan.

Onaylanmamış raporun daha sonra onaylanması, geçmiş PDF içeriğinin sessizce değiştirilmesine neden olmamalıdır.

PDF çıktısı resmi asansör uygunluk belgesi veya nitelikli elektronik imzalı belge olarak tanımlanmamalıdır.

## 29. PDF indirme güvenliği

PDF dosyaları yalnızca yetkili kullanıcılar tarafından indirilebilmelidir.

- Organizasyon izolasyonu
- Görev erişim yetkisi
- Rapor sürümü doğrulaması
- Güvenli dosya adı
- Doğru Content-Type
- Doğru Content-Disposition
- Dosya boyutu kontrolü
- Yetkisiz doğrudan bağlantı engeli
- Hassas kişisel verilerin korunması

İndirme tamamlanmadan başarı mesajı gösterme.

PDF gerçekten oluşturulmamış veya erişilebilir değilse PDF İndir işlemini kullanılabilir gösterme.

İndirme başarısızlığında tekrar deneme imkanı sun.

Android dosya erişiminde gereksiz geniş depolama izinleri isteme.

İndirilen hassas belgelerin cihaz üzerindeki saklama ve paylaşım yaklaşımını teknik karar olarak kullanıcı onayına sun.

Ayrı bir PDF ön izleme ana ekranı oluşturma. Mevcut rapor görüntüleme bileşenlerini uygun ölçüde kullan.

## 30. Müşteri teslim ve imza bilgileri

PDD-019 kapsamında geliştirilen gerçek teslim ve imza kayıtlarını kullan.

Desteklenen durumlar:

- Müşteri İmzası Alındı
- Müşteri İmzası Alınamadı
- Yeniden İmza Gerekiyor
- Teslim Kaydı Bekliyor

Mevcut kayıtlar destekliyorsa aşağıdaki bilgileri göster:

- Teslim alan kişi
- Yetkisi
- Teslim tarihi ve saati
- İlgili rapor sürümü
- İmza geçerlilik durumu
- İmza alınamama gerekçesi

Müşteri imzası ile yönetici onayı birbirinden bağımsız gösterilmelidir.

İmza görselini ana görev listesinde açık biçimde gösterme.

İmza görseline yalnızca mevcut yetkilendirilmiş görüntüleme altyapısı üzerinden erişilmelidir.

İmza görselinin PDF içine dahil edilmesi konusunda kullanıcı onayı almadan yeni bir veri paylaşım politikası oluşturma.

## 31. Bildirim ve güncelleme davranışı

Mevcut bildirim altyapısını incele.

Yeni yönetici değerlendirmesi bulunan görevlerde yalnızca gerçek okunmamış veya yeni değerlendirme kaydı varsa Yeni etiketi göster.

Aşağıdaki olaylar mevcut altyapı üzerinden desteklenmelidir:

- Görev onaylandı.
- Düzeltme istendi.
- Yönetici açıklaması eklendi.

RefreshIndicator ile aşağı çekerek yenileme özelliği ekle.

Ekrana geri dönüldüğünde görev durumlarını yeniden doğrula.

Son güncelleme zamanı gösterilecekse gerçek başarılı veri yükleme zamanını kullan.

CRM entegrasyonu henüz yapılmadığı için aşağıdaki gibi yanıltıcı ifadeler kullanma:

- Web CRM ile senkronize edildi.
- Web yöneticisine bildirim gönderildi.
- CRM üzerinden onaylandı.

Gerçek push bildirim altyapısı bu aşamanın kapsamı dışındadır.

## 32. Bilgilendirme kartı

Ekranın alt içerik bölümünde mevcut kurumsal bilgilendirme kartını kullan.

Başlık:

“Görev Onay Süreci Hakkında”

Açıklama:

“Teknik işlemler ve müşteri teslim kayıtları tamamlandıktan sonra görev yönetici değerlendirmesine sunulur. Görev, yetkili yönetici tarafından onaylandığında tamamlanmış olarak kaydedilir.”

Alt açıklama:

“Düzeltme istenen görevlerde yönetici açıklamalarını inceleyerek gerekli güncellemeleri yapabilirsiniz.”

## 33. Boş liste durumları

Aşağıdaki boş durumları birbirinden ayır:

- Onay Bekleyen Göreviniz Yok
- Düzeltme Bekleyen Göreviniz Yok
- Henüz İşlem Geçmişiniz Yok
- Tamamlanan Göreviniz Yok
- İptal Edilen Göreviniz Yok
- Sonuç Bulunamadı

Arama veya filtre nedeniyle sonuç bulunmadığında Filtreleri Temizle işlemi sun.

Bağlantı hatasını boş görev listesi olarak gösterme.

## 34. Yükleniyor ve hata durumları

Mevcut uygulama yaklaşımına uygun yükleniyor bileşenlerini kullan.

Aşağıdaki hata durumlarını destekle:

- Görev geçmişi yüklenemedi.
- Yönetici değerlendirmesi görüntülenemedi.
- Servis raporu açılamadı.
- PDF dosyası indirilemedi.
- Bağlantı hatası oluştu.
- Görev bilgileri güncellenemedi.
- Revizyon başlatılamadı.
- Yetkisiz erişim.
- İlgili rapor sürümü bulunamadı.

Gerekli durumlarda Tekrar Dene işlemi sun.

Bir görev kartının ayrıntıları yüklenemediğinde bütün ekranın kullanılmaz hale gelmesini engelle.

## 35. Navigasyon entegrasyonu

Mevcut beş sekmeli alt navigasyonu aynen koru:

1. Ana Sayfa
2. Görevler
3. Takvim
4. Müşteriler
5. Ayarlar

Görev Onay Durumu ve İşlem Geçmişi ekranı Görevler bölümünün alt ekranı olmalıdır.

Görevler sekmesi aktif gösterilmelidir.

Yeni bir Onaylar, Raporlar veya Geçmiş ana navigasyon sekmesi ekleme.

Görevlerim ekranından bu modüle erişilebilen belirgin ve kurumsal tasarımla uyumlu bir bağlantı oluştur.

Bağlantının konumunu mevcut Görevlerim ekranını inceleyerek kullanıcı onayına sun.

Bu ekran liste ve takip ekranı olduğu için sabit Kaydet veya Onaya Gönder işlem çubuğu oluşturma.

Gerekli işlemleri ilgili görev kartlarının içerisinde göster.

## 36. Rol ve organizasyon yetkilendirmesi

Bu ekran kişisel görev geçmişi ekranıdır.

FIELD_PERSONNEL yalnızca yetkili olduğu kendi görevlerine erişebilmelidir.

COMPANY_ADMIN kullanıcısı için mevcut kişisel saha görevi yetkileri korunmalıdır.

Bu ekran üzerinden COMPANY_ADMIN rolüne şirket genelindeki görevleri görüntüleyen yeni bir yönetim paneli oluşturma.

Mevcut yönetici değerlendirme API'lerinin yetkilerini değiştirme.

Aşağıdaki işlemler teknisyene kesinlikle verilmemelidir:

- Yönetici adına görev onaylama.
- Yönetici adına görev reddetme.
- Başka personelin görev geçmişine erişme.
- Yönetici açıklamalarını değiştirme.
- Geçmiş işlem kayıtlarını silme.
- Görev atama.
- Personel yönetimi.
- Tamamlanmış görevleri düzenleme.
- İptal edilmiş görevleri yeniden etkinleştirme.

Başka organizasyonun görev, rapor, değerlendirme, PDF veya imza kayıtlarına erişim engellenmelidir.

Yetkilendirme yalnızca Flutter arayüzüne bırakılmamalıdır.

Geçmişte kullanıcıya atanmış ancak sonradan başka personele devredilmiş görevlerin erişim politikasını ayrı teknik karar olarak kullanıcı onayına sun.

## 37. Veritabanı tasarımı

Öncelikle mevcut tabloları incele:

- `gorevler`
- `gorev_islem_gecmisi`
- `onay_islemleri`
- `servis_raporlari`
- `musteri_imzalari`
- `bildirimler`
- `bakim_formlari`
- `ariza_mudahale_formlari`
- `kullanilan_malzemeler`
- `saha_fotograflari`
- `saha_belgeleri`

Mevcut veriler üzerinden ekranın gereksinimlerinin karşılanıp karşılanamadığını belirle.

Sırf yeni ekran geliştiriliyor diye yeni tablo oluşturma.

İşlem geçmişi, yönetici değerlendirmeleri veya rapor sürümleri için gereksiz veri kopyalama yapma.

Gerekli sorgu indekslerini değerlendir.

Organizasyon, görev, kullanıcı, rapor ve değerlendirme ilişkilerinin tutarlılığını koru.

## 38. Flyway migration yönetimi

Mevcut son migration sürümünü doğrula.

PDD-019 kapsamında V10 oluşturulmuşsa ve yeni veritabanı değişikliği gerçekten gerekiyorsa V11 migration önerisini kullanıcı onayına sun.

Olası dosya adı:

`V11__task_approval_status_and_operation_history.sql`

Ancak mevcut şema yeterliyse V11 oluşturma.

- Önceki migration dosyalarını değiştirme.
- Mevcut kayıtları silme.
- Veritabanını sıfırlama.
- Sahte geçmiş işlem veya onay kaydı üretme.
- Migration değişikliklerini önce izole PostgreSQL ortamında doğrula.

Yerel V9 ve V10 migration durumunu salt okunur sorgularla kontrol et.

Yerel geliştirme veritabanına herhangi bir migration uygulamadan önce kullanıcıdan ayrıca onay al.

## 39. Backend API tasarımı

Mevcut `/api/tasks` isimlendirmesini ve katmanlı mimariyi koru.

Aşağıdaki işlemleri destekleyecek API sözleşmesini değerlendir:

- Kişisel görev geçmişi listesi.
- Görev geçmişi istatistikleri.
- Görev işlem zaman çizelgesi.
- Yönetici değerlendirme geçmişi.
- Geçmiş rapor sürümleri.
- Belirli rapor sürümünün görüntülenmesi.
- Yetkili PDF indirme.

Olası endpointler:

- `GET /api/tasks/history`
- `GET /api/tasks/history/statistics`
- `GET /api/tasks/{id}/history`
- `GET /api/tasks/{id}/approval-history`
- `GET /api/tasks/{id}/reports`
- `GET /api/tasks/{id}/reports/{reportVersion}`
- `GET /api/tasks/{id}/reports/{reportVersion}/pdf`

Bu endpointler öneri niteliğindedir.

Mevcut endpointler aynı işlevleri destekliyorsa yeniden kullan.

Rapor sürümü tek başına benzersiz değilse mevcut gönderim veya rapor kimliği üzerinden güvenli API sözleşmesi oluştur.

Mevcut `/approvals`, `/revision/start`, `/report` ve `/submit` endpointlerinin davranışlarını gereksiz yere değiştirme.

## 40. Backend sorgu performansı

Görev geçmişi sorgularında aşağıdaki konulara dikkat et:

- Organizasyon ve kullanıcı filtrelerinin sorgu seviyesinde uygulanması.
- Sayfalama.
- Kararlı sıralama.
- İstatistiklerin veritabanında hesaplanması.
- N+1 sorgu probleminin önlenmesi.
- Gereksiz büyük DTO yanıtlarının önlenmesi.
- İmza görsellerinin liste yanıtlarına dahil edilmemesi.
- PDF dosyalarının liste yanıtlarına dahil edilmemesi.
- Ayrıntıların ihtiyaç halinde yüklenmesi.
- Mevcut indekslerin uygun kullanımı.

Performans ölçümü yapmadığın işlemler için kesin performans iyileştirmesi iddia etme.

## 41. Flutter mimarisi

Mevcut klasör ve katman yapısını koru.

Gerekli bileşenleri oluştur veya yeniden kullan:

- Görev onay geçmişi ekranı
- Veri modelleri
- Repository
- Service
- Provider veya mevcut durum yönetimi
- API bağlantıları
- Onay istatistik kartı
- Görev geçmişi kartı
- Yönetici değerlendirme kartı
- Dört aşamalı ilerleme göstergesi
- İşlem zaman çizelgesi
- Rapor özet kartı
- Teslim durumu bileşeni
- Arama ve filtreleme bileşeni
- Boş durum bileşeni
- Hata bileşeni
- PDF indirme işlemi

Mevcut ortak widget'ları uygun ölçüde yeniden kullan.

Gereksiz mimari değişiklik yapma.

## 42. Kullanılabilirlik

- Bütün arayüz metinleri Türkçe olmalıdır.
- Mevcut Türkçe yerelleştirme korunmalıdır.
- Dokunulabilir alanlar en az 48 × 48 mantıksal piksel olmalıdır.
- Uzun yönetici açıklamaları okunabilir olmalıdır.
- Küçük ekranlarda yatay taşma olmamalıdır.
- Alt navigasyon sabit kalmalıdır.
- Klavye açıldığında arama alanı kullanılabilir olmalıdır.
- Uzun listelerde kaydırma performansı korunmalıdır.
- Filtreler kullanıcıya açık biçimde gösterilmelidir.
- Açılır kartlar gereksiz veri yüklemesine neden olmamalıdır.

## 43. Backend testleri

En az aşağıdaki senaryoların karşılığını doğrula:

1. Kullanıcının kendi görev geçmişini görüntülemesi.
2. Başka personelin görev geçmişine erişimin engellenmesi.
3. Başka organizasyonun görevlerine erişimin engellenmesi.
4. Onay bekleyen görevlerin doğru listelenmesi.
5. Düzeltme istenen görevlerin doğru listelenmesi.
6. Tamamlanan görevlerin doğru listelenmesi.
7. İptal edilen görevlerin doğru listelenmesi.
8. İstatistiklerin gerçek kayıtlarla eşleşmesi.
9. Birden fazla gönderimin mükerrer görev sayısına neden olmaması.
10. İptal edilen görevlerin tamamlanan istatistiğine dahil edilmemesi.
11. Görev numarasıyla arama.
12. Rapor numarasıyla arama.
13. Türkçe karakterli arama.
14. Tarih aralığı filtresi.
15. Görev türü filtresi.
16. Görev durumu filtresi.
17. Müşteri imza durumu filtresi.
18. Sıralama ve sayfalama.
19. İşlem geçmişinin kronolojik sıralanması.
20. Gerçekleşmemiş olayların geçmişe eklenmemesi.
21. Yönetici değerlendirme geçmişinin korunması.
22. Birden fazla revizyonun ayrı gösterilmesi.
23. Geçmiş rapor sürümünün doğru görüntülenmesi.
24. Güncel taslağın geçmiş rapor yerine gösterilmemesi.
25. Revizyon başlatma yetkisinin korunması.
26. Teknisyenin yönetici adına onay verememesi.
27. Tamamlanan görevin düzenlenememesi.
28. İptal edilen görevin yeniden etkinleştirilememesi.
29. Geçerli müşteri imza durumunun görüntülenmesi.
30. Geçersiz imzanın geçerli gösterilmemesi.
31. Gerekçeli imzasız teslim durumunun doğru gösterilmesi.
32. Yetkili PDF üretimi ve indirilmesi.
33. Yetkisiz PDF erişiminin engellenmesi.
34. PDF içeriğinde doğru rapor sürümünün kullanılması.
35. PDF üzerinde gerçek yönetici onay durumunun belirtilmesi.
36. PDF Türkçe karakter desteği.
37. Önceki görev yaşam döngüsü ve sayaç testlerinin korunması.
38. Önceki servis raporu ve müşteri imzası testlerinin korunması.

Testleri izole PostgreSQL ortamında gerçekleştir.

## 44. Flutter testleri

En az aşağıdaki senaryoları doğrula:

- Ekranın gerçek API verileriyle açılması.
- İstatistik kartlarının doğru değerleri göstermesi.
- İstatistik kartlarına dokunulduğunda filtreleme.
- Düzeltme uyarısının koşullu gösterilmesi.
- Arama.
- Türkçe karakter desteği.
- Durum sekmeleri.
- Filtreleme penceresi.
- Filtrelerin temizlenmesi.
- Sıralama.
- Sayfalama.
- Onay bekleyen görev kartı.
- Düzeltme istenen görev kartı.
- Tamamlanan görev kartı.
- İptal edilen görev kartı.
- İşlem geçmişinin açılması.
- Yönetici değerlendirmesinin görüntülenmesi.
- Düzeltmeleri Yap yönlendirmesi.
- Revizyon başlatma hata durumu.
- Geçmiş rapor görüntüleme.
- Müşteri imza durumunun doğru gösterilmesi.
- PDF indirme başarı ve hata durumları.
- Boş liste durumları.
- Bağlantı hatası.
- Aşağı çekerek yenileme.
- Küçük ekranlarda taşma kontrolü.
- Mevcut alt navigasyonun korunması.
- Teknisyen ekranında yönetici onay butonu bulunmaması.

## 45. Regresyon testleri

Önceki modüllerin işlevlerini bozmadığını doğrula.

Özellikle:

- Giriş ve oturum yönetimi
- Ana Sayfa
- Görevlerim
- Görev Detayı
- Bakım İşlemi
- Arıza ve Servis İşlemi
- Fotoğraf ve Belge Yönetimi
- Malzeme ve Parça Yönetimi
- Türkçe arama
- Görev tamamlama
- Sayaç yönetimi
- Yönetici onay API'leri
- Revizyon başlatma
- Servis raporu
- Müşteri imzası ve teslim onayı

Son kod durumu üzerinden aşağıdaki komutları çalıştır:

- `mvn verify`
- `flutter test`
- `flutter analyze`
- `git diff --check`

Gerçekte çalıştırılmamış testleri başarılı olarak raporlama.

## 46. Manuel kabul senaryoları

Manuel kabul dokümanında aşağıdaki senaryolar bulunmalıdır:

1. Görevlerim ekranından onay geçmişine geçiş.
2. Gerçek istatistiklerin kontrolü.
3. Onay bekleyen görevin görüntülenmesi.
4. Düzeltme istenen görevin görüntülenmesi.
5. Yönetici açıklamasının okunması.
6. Revizyon başlatılması.
7. İlgili teknik işlem ekranına geçiş.
8. Düzeltme sonrası yeniden gönderim.
9. Geçmiş değerlendirmelerin korunması.
10. Tamamlanan görevin salt okunur görüntülenmesi.
11. Kronolojik işlem geçmişinin incelenmesi.
12. Servis raporunun görüntülenmesi.
13. Geçmiş rapor sürümünün görüntülenmesi.
14. PDF indirilmesi ve açılması.
15. Müşteri imza durumunun incelenmesi.
16. Arama, filtreleme ve sıralama.
17. Aşağı çekerek yenileme.

Gerekirse sentetik test görevleri hazırla.

Yerel veritabanına test verisi eklemeden önce kullanıcı onayı al.

Android emülatörünü otomatik başlatma veya otomatik etkileşim gerçekleştirme.

Manuel kabul kullanıcı tarafından yapılacaktır.

## 47. PDD dokümantasyonu

Aşağıdaki dizini oluştur:

`docs/modules/task-approval-history/`

Aşağıdaki belgeleri hazırla:

1. `01-overview.md`
2. `02-requirements.md`
3. `03-architecture.md`
4. `04-business-rules.md`
5. `05-api-contract.md`
6. `06-database-mapping.md`
7. `07-security-and-authorization.md`
8. `08-test-results.md`
9. `09-manual-acceptance.md`
10. `10-design-decisions.md`
11. `11-workflow-integration.md`
12. `12-report-history-and-pdf-generation.md`

Ayrıca aşağıdaki mevcut belgeleri güncelle:

- Ana README
- Prompt indeksi
- Gereksinim izlenebilirlik matrisi
- ER diyagramı
- Veri sözlüğü
- API dokümantasyonu
- Navigasyon mimarisi
- Flyway migration belgeleri

Veritabanı değişikliği yapılmadıysa bunu açıkça belirt.

Her gereksinimin ilgili kod, API, veritabanı ve test karşılığını izlenebilir hale getir.

## 48. Kapsam dışında kalan işlemler

Bu aşamada aşağıdaki modülleri geliştirme:

- Web CRM entegrasyonu
- Yönetici onay paneli
- Şirket genelinde görev yönetimi
- Takvim ekranı
- Müşteriler ekranı
- Bildirimler ana ekranı
- Profil ekranı
- Ayarlar ekranı
- Ayrı PDF ön izleme ana ekranı
- Personel yönetimi
- Fatura ve ödeme yönetimi
- Finansal raporlama
- Gerçek push bildirim altyapısı
- Tam çevrimdışı senkronizasyon
- Yeni ana navigasyon sekmeleri

Yalnızca PDD-020 kapsamındaki işlevleri ve gerekli mevcut modül entegrasyonlarını geliştir.

## 49. Çalışma ortamı kuralları

- CRM projesine müdahale etme.
- CRM veritabanına bağlanma.
- Mobil uygulamayı bağımsız geliştir.
- Android emülatörünü otomatik başlatma.
- Emülatörde otomatik giriş, klavye veya dokunma işlemleri yapma.
- Git commit veya push yapma.
- Kullanıcı verilerini silme.
- Ana PostgreSQL servisini izinsiz durdurma.
- Başlangıçta ve bitişte 8082 portunu kontrol et.
- Yalnızca kendi başlattığın geçici süreçleri kapat.
- Test başarısız olsa bile geçici süreçleri temizle.
- Kullanıcıya ait çalışan süreçlere müdahale etme.
- Önceki PDD promptlarını değiştirme.

## 50. Geliştirme öncesi zorunlu teknik karar onayı

Kodlamaya başlamadan önce mevcut sistemi incele ve aşağıdaki konularda teknik önerilerini sun:

1. PDD-019 ve PDD-019-R01 nihai geliştirme durumu.
2. Görev geçmişine dahil edilecek görev durumları.
3. İstatistiklerin hesaplanma yöntemi.
4. Revizyon başlatılmış görevlerin hangi kategoride gösterileceği.
5. Tarih filtrelerinin hangi kayıt zamanı üzerinden uygulanacağı.
6. Sayfalama, sıralama ve arama API sözleşmesi.
7. Mevcut görev işlem geçmişi kayıtlarının yeterliliği.
8. Yönetici değerlendirme geçmişinin veri kaynakları.
9. Yapılandırılmış düzeltme alanlarının gerekliliği.
10. Geçmiş rapor sürümlerinin değişmez gönderim kayıtlarından görüntülenmesi.
11. PDF üretim teknolojisi ve bağımlılık seçimi.
12. PDF üretim, saklama, indirme ve sürümleme yaklaşımı.
13. İmza görselinin PDF içerisinde bulunup bulunmayacağı.
14. Mevcut ve geçmiş görevlerin erişim yetkileri.
15. Görevlerim ekranından yeni modüle erişim konumu.
16. Mevcut veritabanı şemasının yeterliliği ve olası V11 migration.
17. V9 ve V10 migration durumları.
18. Bildirim ve yeni değerlendirme göstergesi.
19. Yerel test verileri ve manuel kabul yaklaşımı.

Teknik kararları kullanıcı onayına sun.

Onayları `prompts/Modules/TaskHistory/020-A-decisions.md` dosyasına arşivle.

Kullanıcı onayı alınmadan yeni bağımlılık ekleme, migration oluşturma veya mevcut iş kurallarını değiştirme.

Onay alındıktan sonra yalnızca plan hazırlayıp durma. Backend, frontend, veritabanı, güvenlik, test ve dokümantasyon geliştirmelerini fiilen tamamla.

## 51. Nihai geliştirme raporu

Geliştirme tamamlandığında aşağıdaki bilgileri ayrıntılı olarak raporla:

- Tamamlanan işlevler
- Oluşturulan ve güncellenen dosyalar
- Backend endpointleri
- Flutter ekranı ve ortak bileşenler
- Görev istatistikleri
- Arama, filtreleme ve sıralama
- Sayfalama
- İşlem geçmişi
- Yönetici değerlendirme geçmişi
- Revizyon entegrasyonu
- Geçmiş rapor sürümleri
- PDF üretim ve indirme sonuçları
- Müşteri imza durumu entegrasyonu
- Rol ve organizasyon izolasyonu
- Veritabanı değişiklikleri
- Flyway migration durumu
- Backend test sonuçları
- Flutter test sonuçları
- Toplam başarılı otomatik test sayısı
- Flutter analyze sonucu
- Regresyon testleri
- PDD arşivleme ve SHA-256 doğrulaması
- Tamamlanan dokümantasyon
- Bilinen sınırlılıklar
- Manuel kabul adımları
- Kalan çalışmalar
- Geçici süreçlerin durumu
- 8082 portunun son durumu

Tamamlanmamış veya doğrulanmamış hiçbir işlevi tamamlanmış olarak raporlama.

PDD-020 kapsamındaki geliştirmeler tamamlandığında dur ve kullanıcı değerlendirmesini bekle.

PDD-021 geliştirmesine geçme.