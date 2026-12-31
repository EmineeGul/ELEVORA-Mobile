# PDD-012 – Arıza ve Servis İşlemi Modülünün Geliştirilmesi

## 1. Proje bağlamı

ELEVORA Mobile projesinin geliştirilmesine mevcut kod tabanı üzerinden devam et.

Proje dizini:

`C:\Mobil\ELEVORA Mobile`

Teknolojiler:

- Frontend: Flutter ve Dart
- Backend: Java 17 ve Spring Boot
- Veritabanı: PostgreSQL
- Veritabanı migration yönetimi: Flyway
- Backend portu: 8082
- Mobil veritabanı: elevora_mobile_db
- Mimari: Mevcut katmanlı mimari
- Geliştirme yaklaşımı: Prompt Driven Development (PDD)

Daha önce geliştirilen ve onaylanan ekranlar:

1. Giriş Ekranı
2. Ana Sayfa
3. Görevlerim
4. Görev Detayı
5. Bakım İşlemi

Bu aşamada altıncı ekran olan **Arıza ve Servis İşlemi** ekranını frontend, backend, veritabanı, iş kuralları, yetkilendirme, testler ve dokümantasyon dahil olmak üzere geliştir.

Yalnızca görsel bir prototip oluşturma. Ekran gerçek verilerle çalışan işlevsel bir modül olmalıdır.

## 2. PDD arşivleme kuralları

Herhangi bir kod değişikliği gerçekleştirmeden önce bu promptun tamamını değiştirmeden aşağıdaki dosyada arşivle:

`prompts/Modules/FaultService/012-fault-and-service-operation.md`

- Promptu özetleme.
- Promptun ifadelerini değiştirme.
- Hiçbir bölümü çıkarma.
- Prompt indeksini güncelle.
- Arşivlenen promptun kaynak metinle eşleşmesini doğrula.
- Önceki PDD promptlarını değiştirme.
- Sonradan verilen iş kuralı kararlarını ayrı prompt dosyalarında sakla.
- Revizyon ve doğrulama promptları için mevcut R01 ve V01 isimlendirme yaklaşımını koru.

Bu prompt geliştirme promptudur.

Sana verilen Stitch ekran görüntüsü yalnızca tasarım referansıdır. Stitch tasarım promptları daha sonra kullanıcı tarafından toplu olarak arşivlenecektir.

Şu aşamada Stitch promptu oluşturma veya arşivleme.

## 3. Mevcut projeyi analiz et

Geliştirmeye başlamadan önce aşağıdaki yapıları incele:

- Mevcut gereksinim dokümanları.
- PDD-001 ile PDD-011 arasındaki ilgili promptlar.
- PDD-011-A iş kuralı kararları.
- Görev Detayı modülü.
- Görev başlatma ve devam ettirme işlemleri.
- Bakım İşlemi modülü.
- Görev durumları ve geçiş kuralları.
- Görev türleri ve öncelikleri.
- Arıza müdahale formları tablosu.
- Kontrol listeleri ve kontrol cevapları.
- Saha notları.
- Saha fotoğrafları.
- Kullanılan malzemeler.
- Görev işlem geçmişi.
- Organizasyon izolasyonu.
- JWT kimlik doğrulama ve rol yönetimi.
- Mevcut Flutter navigasyon yapısı.
- Ortak widget ve tema bileşenleri.
- Mevcut Flyway migration dosyaları.
- Backend ve Flutter test altyapısı.

Mevcut projede bulunan yapıları yeniden oluşturma.

Bakım İşlemi modülündeki uygun bileşenleri yeniden kullan.

Mevcut çalışan ekranları ve işlevleri bozma.

## 4. Bağımsız mobil uygulama kuralı

ELEVORA Mobile şu anda CRM web uygulamasından bağımsız olarak geliştirilmektedir.

Bu nedenle:

- CRM web uygulamasına müdahale etme.
- CRM veritabanına bağlanma.
- CRM API çağrısı gerçekleştirme.
- CRM backend'ini başlatma.
- CRM entegrasyonunu etkinleştirme.
- Sahte CRM kimlikleri üretme.
- CRM bağlantısını zorunlu hale getirme.

Arıza ve servis kayıtları yerel mobil veritabanında oluşturulabilmeli, güncellenebilmeli ve görüntülenebilmelidir.

Gelecekte gerçekleştirilecek CRM entegrasyonuna uygun veri modeli korunmalıdır.

## 5. Tasarım referansı ve görsel özgürlük

Sana verilen Stitch ekran görüntüsünü incele.

Görseli piksel düzeyinde birebir kopyalamak zorunda değilsin.

Aşağıdaki durumlarda tasarımı değiştirebilirsin:

- Görseldeki bir alan mevcut veri modeliyle uyumlu değilse.
- Bir bileşen mobil kullanılabilirliği olumsuz etkiliyorsa.
- Bir alan gereksiz veri tekrarına neden oluyorsa.
- Görseldeki işlev mevcut yetkilendirme kurallarına aykırıysa.
- Bir bileşen henüz geliştirilmemiş başka bir modüle bağlıysa.
- Dar ekranlarda taşma veya erişilebilirlik problemi oluşuyorsa.
- Mevcut Bakım İşlemi ekranıyla tasarım tutarsızlığı oluşuyorsa.

Ancak temel kurumsal kimliği koru.

Yapılan önemli tasarım değişikliklerini gerekçeleriyle dokümante et.

Görselde bulunan örnek müşteri, teknisyen, görev, tarih, arıza ve malzeme bilgilerini üretim koduna sabit veri olarak yazma.

## 6. Kurumsal tasarım sistemi

Mevcut ELEVORA Mobile temasını kullan.

Temel renkler:

- Lacivert: #102D4F
- Turkuaz: #008F91
- Arka plan: #F5F7FA
- Kart yüzeyi: #FFFFFF
- İkincil metin: #64748B
- Kenarlık: #E2E8F0
- Başarı: #16A34A
- Uyarı: #D97706
- Hata ve kritik durum: #DC2626
- Bilgilendirme: #2563EB

Mevcut tema tanımlarıyla uyumlu hareket et.

Yeni ve bağımsız bir tasarım sistemi oluşturma.

Bakım İşlemi ekranındaki kart yapısı, tipografi, boşluklar, durum etiketleri, işlem düğmeleri ve navigasyon bileşenleriyle görsel bütünlük sağla.

Tüm kullanıcı arayüzü metinleri Türkçe olmalıdır.

## 7. Görev akışına entegrasyon

Görev Detayı ekranındaki mevcut görev başlatma ve devam ettirme mekanizmasını kullan.

Görev türüne göre yönlendirme gerçekleştir:

- Bakım görevi → Mevcut Bakım İşlemi ekranı.
- Arıza müdahalesi görevi → Arıza ve Servis İşlemi ekranı.
- Servis kontrolü görevi → Arıza ve Servis İşlemi ekranının servis türüne uyarlanmış hali.

Mevcut enum değerlerini incele ve gerçek görev türlerini esas al.

Görev başlatma kurallarını değiştirme.

Önceden onaylanan kurallar korunmalıdır:

- Teknisyen aynı anda birden fazla devam eden göreve sahip olabilir.
- Başlatılmış görev tekrar başlatıldığında yeni bir işlem kaydı oluşturulmamalıdır.
- Görev başlangıç zamanı yeniden yazılmamalıdır.
- Teknisyen yalnızca yetkili olduğu görev üzerinde işlem yapabilmelidir.
- Tamamlanmış, kapatılmış, iptal edilmiş veya düzenlemeye kapalı görevler değiştirilememelidir.

Görev başlatma işleminin mevcut durum geçişleriyle uyumlu olmasını sağla.

## 8. Ekranın genel yerleşimi

Ekranda aşağıdaki bölümler bulunmalıdır:

1. Üst uygulama çubuğu.
2. Aktif görev özet kartı.
3. Yüksek öncelik ve güvenlik uyarıları.
4. Müdahale süresi.
5. Servis işlemi ilerleme göstergesi.
6. Müşteri arıza bildirimi veya servis talebi.
7. İlk inceleme.
8. Arıza teşhisi.
9. Yapılan teknik müdahaleler.
10. Müdahale sonrası kontroller.
11. Kullanılan ve değiştirilen malzemeler.
12. Arıza ve servis fotoğrafları.
13. Teknisyen açıklamaları.
14. Müdahale sonucu.
15. Asansörün müdahale sonrası durumu.
16. Ek müdahale ve takip gereksinimi.
17. Kayıt durumu.
18. Sabit işlem düğmeleri.
19. Mevcut beş sekmeli alt navigasyon.

Ana içerik dikey olarak kaydırılabilir olmalıdır.

Uzun form nedeniyle uygun bölümlerde açılabilir ve kapanabilir kartlar kullan.

Kullanıcının hangi bölümleri tamamladığını kolayca görebilmesini sağla.

## 9. Üst uygulama çubuğu ve navigasyon

Üst uygulama çubuğunda:

- Geri dönüş oku.
- Arıza ve Servis İşlemi başlığı.
- Mevcut bildirim bileşeni.

bulunmalıdır.

Servis kontrolü görevlerinde başlık görev türüne uygun olarak değiştirilebilir.

Mevcut beş sekmeli alt navigasyonu koru:

- Ana Sayfa
- Görevler
- Takvim
- Müşteriler
- Ayarlar

Görevler sekmesi aktif olmalıdır.

Yeni bir navigasyon sistemi oluşturma.

Henüz geliştirilmemiş navigasyon hedefleri için mevcut davranışı koru.

## 10. Aktif görev özet kartı

Backend'den alınan gerçek görev bilgilerini göster:

- Görev numarası.
- Görev türü.
- Görev başlığı.
- Müşteri bilgisi.
- Asansör bilgisi.
- Görev durumu.
- Görev önceliği.
- Atanan teknisyen.
- Mevcutsa konum bilgisi.

Görev durumu ile görev önceliğini ayrı etiketlerle göster.

Mevcut veri modelinde müşteri veya asansör adı bulunmuyorsa sahte isim üretme.

PDD-011'de kullanılan mevcut gösterim yaklaşımını koru ve sınırlılığı dokümante et.

## 11. Acil görev ve güvenlik uyarıları

Mevcut öncelik enum değerlerini kullan.

PDD-008 kapsamında onaylanan Yüksek ve Kritik öncelik yaklaşımıyla tutarlı hareket et.

Yüksek öncelikli görevlerde öncelik uyarısı göster.

Kritik görevlerde daha belirgin güvenlik uyarısı göster.

Normal görevlerde gereksiz acil durum uyarısı gösterme.

Örnek uyarı:

“Müdahale öncesinde mevcut güvenlik durumunu değerlendiriniz ve yetkili çalışma prosedürlerini uygulayınız.”

Görev önceliği ile teknisyenin tespit ettiği teknik arıza seviyesini birbirine karıştırma.

Uygulama teknik onarım talimatı veya resmi güvenlik onayı üretmemelidir.

## 12. Müdahale süresi

Bakım İşlemi ekranındaki süre bileşenini yeniden kullan.

Gösterilecek bilgiler:

- Gerçek başlangıç zamanı.
- Geçen süre.
- Mevcutsa planlanan süre.

Geçen süre backend'deki gerçek görev başlangıç zamanından hesaplanmalıdır.

Ekran kapatılıp tekrar açıldığında süre sıfırlanmamalıdır.

Uygulama yeniden başlatıldığında süre doğru hesaplanmalıdır.

Teknisyen başlangıç zamanını manuel olarak değiştirememelidir.

Timer ve diğer kaynaklar ekran kapatıldığında düzgün şekilde temizlenmelidir.

## 13. Servis işlemi ilerlemesi

Aşağıdaki altı mantıksal aşamayı esas al:

1. İlk inceleme.
2. Arıza teşhisi veya servis değerlendirmesi.
3. Teknik müdahale.
4. Son kontroller.
5. Müdahale değerlendirmesi.
6. Rapor hazırlığına uygunluk.

Her aşamanın tamamlanma durumunu gerçek form verileri ve doğrulama kuralları üzerinden hesapla.

İlerleme yüzdesini tamamlanan aşama sayısına göre hesapla.

Örnek:

3/6 aşama tamamlandıysa ilerleme %50 olmalıdır.

Arıza bulunmayan servis görevlerinde teşhis aşaması, servis değerlendirmesi olarak ele alınmalıdır.

İlerleme yüzdesi:

- Arızanın giderilme oranı değildir.
- Asansörün güvenlik durumu değildir.
- Yönetici onayı değildir.
- Görevin resmi olarak tamamlandığı anlamına gelmez.

Frontend ve backend ilerleme hesapları tutarlı olmalıdır.

Mevcut görev ilerleme sorgusunu gerekiyorsa arıza ve servis işlemlerini destekleyecek şekilde güncelle.

Bakım görevlerinin ilerleme hesabını bozma.

## 14. Müşteri arıza bildirimi veya servis talebi

Bu bölüm salt okunur olmalıdır.

Mevcut veriler kapsamında aşağıdaki bilgileri göster:

- Arıza veya servis kayıt numarası.
- Bildirim tarihi.
- Bildiren kişi.
- Bildirim kanalı.
- Müşteri tarafından bildirilen sorun.
- Servis talebi açıklaması.
- Mevcutsa müşteri iletişim bilgisi.

Mevcut veri modelinde bulunmayan alanlar için sahte veri oluşturma.

Teknisyen orijinal müşteri bildirimini değiştirememelidir.

Müşteri bildirimi ile teknisyenin arıza teşhisi ayrı tutulmalıdır.

Geçerli müşteri telefon numarası mevcutsa telefon uygulamasına yönlendirme desteklenebilir.

Otomatik arama başlatma.

Telefon numarası yoksa çalışmayan bir arama düğmesi gösterme.

## 15. İlk inceleme

Teknisyenin müdahale öncesi gözlemlerini kaydedebileceği bölüm oluştur.

### Asansörün mevcut durumu

- Çalışıyor.
- Düzensiz çalışıyor.
- Çalışmıyor.
- Kullanım dışı.

### Kabinde mahsur kalan kişi durumu

- Var.
- Yok.
- Henüz doğrulanmadı.

Hiçbir seçenek varsayılan olarak seçilmemelidir.

Mahsur kalan kişi bulunduğu belirtilirse ilgili acil durum prosedürlerine ve yetkili personele başvurulması gerektiğini bildiren uyarı göster.

Mahsur kalma durumu henüz doğrulanmadıysa güvenli kullanım önerisine izin verme.

Kişinin kurtarılmasına yönelik teknik müdahale talimatı oluşturma.

### İlk inceleme açıklaması

Çok satırlı metin giriş alanı oluştur.

İlk inceleme bilgileri taslak olarak kaydedilebilmelidir.

Rapor hazırlığı aşamasında gerekli alanların doldurulmuş olması zorunludur.

## 16. Arıza teşhisi

Arıza müdahalesi görevlerinde aşağıdaki alanları destekle.

### Arıza kategorisi

- Kapı sistemi arızası.
- Elektriksel arıza.
- Mekanik arıza.
- Kontrol panosu arızası.
- Motor ve sürücü arızası.
- Sensör arızası.
- Güvenlik sistemi arızası.
- Haberleşme arızası.
- Diğer.
- Henüz belirlenemedi.

Mevcut veri modelindeki uygun enum veya kategori yapısını kullan.

### Arızanın tespit edildiği bileşen

Metin veya mevcut uygun veri kaynağına bağlı seçim alanı.

### Arıza kodu

İsteğe bağlı metin alanı.

Doğrulanmamış üretici hata kodları oluşturma.

### Arıza nedeni ve teşhis açıklaması

Çok satırlı metin alanı.

### Teşhis durumu

- Kesin olarak tespit edildi.
- Ön teşhis yapıldı.
- İleri inceleme gerekli.
- Arıza nedeni belirlenemedi.

### Arıza seviyesi

- Düşük.
- Orta.
- Yüksek.
- Kritik.

Arıza nedeni belirlenemediğinde teknisyen sahte teşhis girmek zorunda kalmamalıdır.

Bu durumda neden belirlenemediğine ilişkin açıklama alınmalıdır.

Kesin teşhis seçildiğinde ilgili teşhis bilgileri zorunlu olmalıdır.

Servis kontrolü görevlerinde arıza bulunmadığında zorunlu arıza teşhisi alanları gösterilmemelidir.

## 17. Yapılan teknik müdahaleler

Birden fazla seçim yapılabilen işlem alanı oluştur.

Örnek işlem türleri:

- Arıza incelemesi yapıldı.
- Elektriksel kontroller gerçekleştirildi.
- Mekanik kontroller gerçekleştirildi.
- Kapı sistemi kontrol edildi.
- Sensör kontrolleri gerçekleştirildi.
- Arızalı parça değiştirildi.
- Gerekli ayarlamalar gerçekleştirildi.
- Temizlik işlemi yapıldı.
- Fonksiyon testleri gerçekleştirildi.
- Diğer teknik müdahaleler.

Bunlar gerçekleştirilen işlemlerin kayıt altına alınması içindir.

Teknisyene teknik onarım talimatı veren bir yapı oluşturma.

Müdahale açıklaması için çok satırlı alan oluştur.

Teknisyen herhangi bir teknik müdahale gerçekleştiremediyse bunu nedenleriyle kaydedebilmelidir.

Parça beklenmesi, erişim sağlanamaması veya uzman personel gereksinimi gibi durumlarda kullanıcı gerçekleştirmediği işlemleri seçmeye zorlanmamalıdır.

İşlem Özetine Geç aşamasında müdahale açıklaması veya müdahale yapılamama açıklaması zorunlu olmalıdır.

## 18. Müdahale sonrası kontroller

PDD-011 kapsamında geliştirilen dinamik kontrol listesi altyapısını yeniden kullan.

Arıza ve servis görevleri için göreve atanmış uygun kontrol listesi gösterilmelidir.

Kontrol maddelerini Flutter kodunda sabit olarak tanımlama.

Kontrol sonuçları:

- Başarılı.
- Başarısız.
- Uygulanamaz.
- Henüz değerlendirilmedi.

Mevcut kontrol cevaplarının veri modeliyle uyumlu eşleme gerçekleştir.

Gerekmedikçe aynı amaca hizmet eden ikinci bir kontrol listesi sistemi oluşturma.

PDD-011-A kurallarını koru:

- Kontrol listesi atanmamışsa kullanıcı bilgilendirilmelidir.
- Taslak kaydetmeye izin verilmelidir.
- Gerekli liste atanmadan işlem özetine geçilmemelidir.
- Rastgele kontrol listesi atanmamalıdır.
- Uygulanamaz yalnızca izin verilen maddelerde seçilebilmelidir.
- İzin verilen zorunlu maddelerde gerekçe alınmalıdır.
- Başarısız kontrol sonuçlarında açıklama alınmalıdır.
- Kritik uygunsuzlukların geçmişi korunmalıdır.

Arıza giderilemediği veya güvenli şekilde test yapılamadığı için bir kontrol gerçekleştirilemiyorsa kullanıcı sahte başarılı veya uygulanamaz sonucu girmeye zorlanmamalıdır.

Mevcut şemanın bu durumu temsil edip edemediğini incele.

Gerekirse “Gerçekleştirilemedi” sonucunun gerekçe, güvenlik etkisi ve rapor hazırlığı kurallarını kullanıcıya sunarak onay al.

Başarısız müdahalelerin dürüst şekilde raporlanabilmesini sağla.

Güvenli kullanım önerisi için gerekli zorunlu güvenlik kontrolleri tamamlanmış ve başarılı olmalıdır.

## 19. Kullanılan ve değiştirilen malzemeler

Mevcut kullanılan_malzemeler tablosunu ve ilgili veri erişim yapısını incele.

Bu aşamada bakım ekranındaki malzeme özet bileşenini yeniden kullan.

Mevcut gerçek kayıtlardan aşağıdaki bilgileri göster:

- Malzeme adı.
- Miktar.
- Ölçü birimi.
- Mevcutsa işlem türü.
- Toplam kayıt sayısı.

Parça değişimi ve kullanılan malzeme ayrımı mevcut veri modelinde destekleniyorsa göster.

Ayrıntılı Malzeme Yönetimi ekranını bu aşamada geliştirme.

Malzeme ekleme işlevi henüz hazır değilse kullanıcıya açıkça bildir.

Sahte ekleme işlemi veya başarılı kayıt mesajı oluşturma.

Stok, satın alma, fiyatlandırma ve finans yönetimi geliştirme.

## 20. Arıza ve servis fotoğrafları

Mevcut saha_fotograflari tablosunu ve bakım ekranındaki fotoğraf özetini yeniden kullan.

Gelecekte desteklenecek kategoriler:

- Müdahale öncesi.
- Arıza tespiti.
- Müdahale sırasında.
- Değiştirilen parça.
- Müdahale sonrası.

Mevcut veri modelinde desteklenen kategorileri esas al.

Göreve bağlı gerçek fotoğraf kayıtlarını veya fotoğraf sayısını göster.

Sahte fotoğraf ve dosya kayıtları oluşturma.

Fotoğraf ve Belge Yönetimi modülü daha sonra ortak bir ekran olarak geliştirilecektir.

Bu aşamada:

- Kamera entegrasyonu oluşturma.
- Galeri entegrasyonu oluşturma.
- Belge yükleme altyapısı oluşturma.
- Ayrı fotoğraf yönetimi ekranı geliştirme.

Henüz hazır olmayan işlemlerde bakım ekranıyla tutarlı davran.

## 21. Teknisyen açıklamaları

Ek gözlemlerin kaydedilebildiği çok satırlı metin alanı oluştur.

Arıza teşhisi ve müdahale açıklamalarını gereksiz yere tekrar isteme.

Mevcut saha notu ve arıza formu veri modelini incele.

Aynı verinin birden fazla tabloda gereksiz şekilde saklanmasını önle.

Metin uzunluğu sınırlarını frontend ve backend tarafında tutarlı uygula.

## 22. Müdahale sonucu

Arıza müdahalesi görevlerinde aşağıdaki sonuçları destekle:

- Arıza giderildi.
- Geçici müdahale yapıldı.
- Arıza giderilemedi.
- İleri inceleme gerekli.

Hiçbir sonuç otomatik seçilmemelidir.

Arıza giderildi sonucu için:

- Arızanın giderildiğine ilişkin açıklama bulunmalıdır.
- Gerekli müdahale sonrası kontroller tamamlanmalıdır.
- Çözülmemiş ve arızanın giderildiği sonucuyla çelişen bulgular bulunmamalıdır.

Geçici müdahale yapıldı sonucu kalıcı çözüm anlamına gelmemelidir.

Arıza giderilemedi veya ileri inceleme gerekli sonuçları rapor hazırlığını tek başına engellememelidir.

Servis kontrolü görevlerinde uygun servis sonuçlarını kullan.

Arıza bulunmayan bir servis görevinde kullanıcıyı “Arıza giderildi” seçmeye zorlama.

Görev durumu, müdahale sonucu ve güvenli kullanım değerlendirmesi ayrı bilgiler olarak saklanmalıdır.

## 23. Asansörün müdahale sonrası durumu

Ayrı bir değerlendirme alanı oluştur.

Seçenekler:

- Kullanıma açılması öneriliyor.
- Kullanım dışı kalması öneriliyor.
- Yetkili değerlendirmesi gerekli.

Hiçbir seçenek varsayılan olarak seçilmemelidir.

Aşağıdaki durumlarda kullanıma açılması önerisine izin verme:

- Giderilmemiş kritik güvenlik uygunsuzluğu.
- Başarısız zorunlu güvenlik kontrolü.
- Güvenli kullanım için gerekli ancak tamamlanmamış kontrol.
- Güvenlik etkisi henüz belirlenmemiş bulgu.
- Mahsur kalma durumunun devam etmesi veya doğrulanmamış olması.
- Güvenli kullanımla çelişen diğer mevcut iş kuralları.

Geçici müdahale yapılması tek başına güvenli kullanım önerisi oluşturmak için yeterli değildir.

Kritik uygunsuzluk giderilmediyse PDD-011-A ile tutarlı olarak kullanım dışı kalması önerilmelidir.

Kritik uygunsuzluk giderildiyse gerekli açıklamalar, yeniden kontroller ve geçmiş kayıtları korunmalıdır.

Kullanıma açılması önerisi resmi periyodik muayene sonucu, yasal uygunluk belgesi veya güvenlik sertifikası olarak sunulmamalıdır.

Backend doğrulaması zorunludur.

Kullanıcı frontend kısıtlamalarını aşarak geçersiz güvenlik değerlendirmesi kaydedememelidir.

## 24. Ek müdahale ve takip gereksinimi

Ek servis müdahalesi gerekiyor mu?

- Evet.
- Hayır.

Evet seçildiğinde aşağıdaki alanları göster:

- Ek müdahale nedeni.
- Ek müdahale açıklaması.
- Önerilen öncelik.
- Önerilen müdahale tarihi.

Örnek nedenler:

- Yedek parça gerekli.
- Uzman teknik personel gerekli.
- İleri arıza incelemesi gerekli.
- Üretici teknik desteği gerekli.
- Ek güvenlik değerlendirmesi gerekli.
- Diğer.

Aşağıdaki müdahale sonuçlarında takip gereksinimi ve açıklaması zorunlu olmalıdır:

- Geçici müdahale yapıldı.
- Arıza giderilemedi.
- İleri inceleme gerekli.

Önerilen öncelik mevcut görev önceliği yapısıyla uyumlu olmalıdır.

Teknisyen mevcut görevin önceliğini doğrudan değiştirememelidir.

Teknisyen başka personele görev atayamamalıdır.

Bu aşamada otomatik takip görevi oluşturma.

Takip gereksinimini daha sonra yönetici tarafından değerlendirilebilecek şekilde kaydet.

## 25. Taslak kaydetme

Bakım İşlemi modülündeki taslak kaydetme yaklaşımını yeniden kullan.

Taslak kaydetme sırasında:

- Tamamlanmamış alanlara izin ver.
- Veri tipi ve güvenlik açısından geçersiz kayıtları reddet.
- Girilmiş alanların tutarlılığını doğrula.
- Kaydedilen bilgileri gerçek veritabanında sakla.
- Görev durumunu değiştirme.
- Yeni bir görev oluşturma.
- Yönetici onay sürecini başlatma.

Aynı görev için işlem formunun tekrar açılması yeni ve gereksiz bir form oluşturmamalıdır.

Kaydedilen taslak ekran yeniden açıldığında eksiksiz yüklenmelidir.

Kayıt işlemi atomik olmalıdır.

Eşzamanlı düzenlemelerde mevcut optimistic locking veya taslak sürümü yaklaşımını kullan.

Eski taslak sürümüyle yapılan güncellemeler HTTP 409 ile reddedilmelidir.

Kullanıcıya veri çakışması anlaşılır şekilde bildirilmelidir.

## 26. Kayıt durumu

Aşağıdaki durumları destekle:

- Tüm değişiklikler kaydedildi.
- Kaydedilmemiş değişiklikler var.
- Kaydediliyor.
- Kaydetme başarısız oldu.

Son başarılı kayıt zamanını gerçek sunucu verisinden göster.

Backend kaydı gerçekleşmeden başarılı kayıt mesajı gösterme.

Ağ hatası oluştuğunda kullanıcının ekrandaki verilerini kaybetmesini önle.

Çevrimdışı senkronizasyon henüz geliştirilmediğinden gerçekleşmemiş senkronizasyon işlemlerini başarılı gösterme.

## 27. Sabit işlem düğmeleri

Alt navigasyonun hemen üzerinde iki sabit işlem düğmesi bulunmalıdır:

- Taslak Kaydet.
- İşlem Özetine Geç.

Bakım İşlemi ekranındaki mevcut görsel yaklaşımı koru.

İşlem Özetine Geç işlemi öncesinde backend tarafından rapor hazırlığına uygunluk doğrulaması yapılmalıdır.

Doğrulanacak temel koşullar:

- İlk inceleme tamamlanmış olmalıdır.
- Arıza teşhisi veya teşhis yapılamama açıklaması kaydedilmiş olmalıdır.
- Servis görevlerinde gerekli servis değerlendirmesi tamamlanmış olmalıdır.
- Teknik müdahale veya müdahale yapılamama açıklaması bulunmalıdır.
- Gerekli son kontrol sonuçları kaydedilmiş olmalıdır.
- Başarısız veya uygulanamaz kontroller için gerekli gerekçeler bulunmalıdır.
- Müdahale sonucu seçilmiş olmalıdır.
- Asansörün müdahale sonrası durumu değerlendirilmiş olmalıdır.
- Gerekiyorsa ek müdahale bilgileri doldurulmuş olmalıdır.
- Çelişkili güvenlik değerlendirmeleri bulunmamalıdır.

Eksik koşulları kullanıcıya anlaşılır şekilde göster.

Arızanın giderilememesi tek başına işlem özetine geçişi engellememelidir.

İşlem Özeti ekranı henüz geliştirilmediği için PDD-011'de kullanılan hazırlık doğrulama yaklaşımını koru.

Başarılı hazırlık doğrulamasında kullanıcıya gerçek durumu bildir.

Bu aşamada:

- Görevi tamamlanmış duruma getirme.
- Yönetici onayına gönderme.
- Müşteri imzası alma.
- PDF oluşturma.
- Yeni bir İşlem Özeti ekranı geliştirme.

## 28. Kaydedilmemiş değişiklikler

Aşağıdaki işlemlerde kaydedilmemiş değişiklikleri kontrol et:

- Üst geri dönüş düğmesi.
- Android sistem geri düğmesi.
- Alt navigasyon sekmeleri.
- Bildirim ekranına yönlendirme.
- Mevcut diğer ekran değiştirme işlemleri.

Uygun durumda aşağıdaki seçenekleri göster:

- İşleme Dön.
- Kaydet ve Çık.
- Kaydetmeden Çık.

Kaydet ve Çık seçildiğinde kayıt başarılı olmadan ekranı kapatma.

Kaydetmeden Çık seçildiğinde son başarılı kayıt korunmalıdır.

Bakım İşlemi ekranındaki mevcut ortak davranışları yeniden kullan.

## 29. Backend geliştirme

Mevcut Spring Boot katmanlı mimarisine uygun geliştirme yap.

Gerekli controller, service, repository, entity, DTO, mapper, enum ve validation sınıflarını oluştur veya güncelle.

Önerilen API yapısı:

- POST `/api/tasks/{taskId}/fault-service`
- GET `/api/tasks/{taskId}/fault-service`
- PUT `/api/tasks/{taskId}/fault-service/draft`
- GET `/api/tasks/{taskId}/fault-service/readiness`

Bu endpoint isimleri öneridir.

Mevcut API isimlendirme kuralları daha uygun bir yapı gerektiriyorsa tutarlı şekilde düzenle ve gerekçesini dokümante et.

API işlemleri aşağıdaki işlevleri desteklemelidir:

- Göreve bağlı işlem formunun oluşturulması veya mevcut formun alınması.
- Mevcut işlem verilerinin görüntülenmesi.
- Taslak kaydetme.
- Rapor hazırlığına uygunluk kontrolü.

POST işleminin tekrar çağrılması gereksiz form çoğalmasına neden olmamalıdır.

Mevcut global exception handling yapısını kullan.

Uygun HTTP durum kodlarını kullan:

- 400: Geçersiz veri.
- 401: Kimlik doğrulama hatası.
- 403: Yetkisiz işlem.
- 404: Erişilebilir kaydın bulunamaması.
- 409: Durum veya sürüm çakışması.

Organizasyonlar arası kayıt varlığına ilişkin gereksiz bilgi sızdırma.

API sözleşmesini ayrıntılı olarak dokümante et.

## 30. Veritabanı geliştirme

Öncelikle mevcut ariza_mudahale_formlari tablosunu ve ilişkili tabloları incele.

Mevcut tablo yapılarından mümkün olduğunca yararlan.

Gerekli alanlar mevcut değilse veri modelini genişlet.

Yeni tablo veya sütun oluşturmadan önce:

- Mevcut alanlarla eşleme yapılabilir mi?
- Veri tekrarına neden oluyor mu?
- Normalizasyon kuralları korunuyor mu?
- Organizasyon izolasyonu korunuyor mu?
- Mevcut kayıtlarla uyumlu mu?
- Gelecekteki CRM entegrasyonuna uygun mu?

sorularını değerlendir.

Mevcut V1, V2, V3 ve V4 migration dosyalarını değiştirme.

Gerekli olması halinde sıradaki kullanılabilir Flyway sürümüyle yeni migration oluştur.

Önerilen dosya adı:

`V5__fault_service_operation.sql`

V5 başka bir migration tarafından kullanılmışsa mevcut sıralamaya uygun sürümü seç.

Yerel arıza ve servis kayıtlarında CRM kimliği zorunlu olmamalıdır.

Gerekirse ilgili harici CRM kimlik alanlarının nullable yapılmasını değerlendir.

Mevcut kayıtları silme.

Flyway clean çalıştırma.

Veritabanını sıfırlama.

Foreign key, UNIQUE, CHECK ve indeks kurallarını koru.

Güvenlik açısından önemli iş kurallarını mümkün olan yerlerde veritabanı kısıtlarıyla da destekle.

Migration değişikliklerinden sonra ERD, veri sözlüğü ve migration dokümantasyonunu güncelle.

## 31. Yetkilendirme ve organizasyon izolasyonu

Mevcut COMPANY_ADMIN ve FIELD_PERSONNEL rollerini kullan.

Yeni rol oluşturma.

FIELD_PERSONNEL yalnızca kendi organizasyonundaki kendisine atanmış ve düzenlenebilir görevlerde işlem yapabilmelidir.

COMPANY_ADMIN yetkilerini mevcut onaylanmış kurallara göre uygula.

Şirket yöneticisinin başka bir teknisyen adına saha müdahalesi kaydı oluşturmasına kendiliğinden izin verme.

Mevcut kurallarda belirsizlik varsa kullanıcı onayı al.

Her backend işleminde:

- Geçerli oturum.
- Aktif kullanıcı.
- Aktif organizasyon.
- Rol.
- Görev organizasyonu.
- Görev ataması.
- Görev türü.
- Görev düzenlenebilirliği.

kontrol edilmelidir.

Frontend'den gönderilen kullanıcı veya organizasyon kimliğine güvenme.

Organizasyon ve kullanıcı bilgilerini doğrulanmış oturumdan al.

Başka organizasyona ait göreve erişim veya kayıt işlemi engellenmelidir.

## 32. Flutter geliştirme

Mevcut Flutter klasör yapısını koru.

Gerekli:

- Model.
- Service.
- Repository.
- Provider veya mevcut durum yönetimi bileşeni.
- Screen.
- Widget.
- Validator.

sınıflarını oluştur veya güncelle.

Önerilen ekran dosyası:

`frontend/lib/screens/tasks/fault_service_screen.dart`

Mevcut isimlendirme standardına uy.

Backend ile gerçek HTTP bağlantısı kur.

Mevcut token yönetimi, refresh mekanizması ve hata yönetimini yeniden kullan.

Otomatik giriş mekanizması ekleme.

Giriş ekranında kullanıcı tarafından onaylanan mevcut oturum davranışını değiştirme.

Hardcoded kullanıcı adı, parola, JWT veya test oturumu kullanma.

Bakım ekranıyla ortak kullanılabilecek bileşenleri uygun şekilde yeniden kullan.

Gereksiz büyük refactoring gerçekleştirme.

## 33. Responsive tasarım ve kullanıcı deneyimi

390 × 844 mantıksal piksel referans boyutunu dikkate al.

Daha küçük ve daha büyük ekranlara uyum sağla.

Aşağıdaki durumları destekle:

- Yükleniyor.
- Boş veri.
- Ağ hatası.
- Yetkisiz erişim.
- Kayıt bulunamadı.
- Geçersiz görev durumu.
- Form doğrulama hatası.
- Kayıt başarısı.
- Kayıt çakışması.

Mobil klavye açıldığında metin alanları erişilebilir kalmalıdır.

Sabit işlem düğmeleri içerik üzerinde taşmaya neden olmamalıdır.

Uzun metinler ve büyük yazı boyutları desteklenmelidir.

Durumları yalnızca renklerle ifade etme.

Dokunulabilir alanların yeterli büyüklükte olmasını sağla.

## 34. Backend testleri

Mevcut test altyapısını kullanarak en az aşağıdaki senaryoları doğrula:

1. Yetkili teknisyen arıza formunu oluşturabilir.
2. Yetkili teknisyen servis formunu oluşturabilir.
3. Bakım görevi için arıza formu oluşturulamaz.
4. Başlatılmamış veya düzenlenemez görevde işlem yapılamaz.
5. Tekrar form oluşturma isteği gereksiz kayıt üretmez.
6. Mevcut görev başlangıç zamanı korunur.
7. Taslak kaydetme başarılıdır.
8. Eksik form taslak olarak kaydedilebilir.
9. Kaydedilen taslak tekrar okunabilir.
10. Müşteri bildirimi teknisyen tarafından değiştirilemez.
11. Geçersiz enum değerleri reddedilir.
12. Başarısız kontrol açıklaması doğrulanır.
13. İzin verilmeyen maddede Uygulanamaz sonucu reddedilir.
14. Zorunlu Uygulanamaz gerekçesi doğrulanır.
15. Giderilmemiş kritik bulguda güvenli kullanım önerisi reddedilir.
16. Başarısız zorunlu güvenlik kontrolünde güvenli kullanım önerisi reddedilir.
17. Geçici müdahalede gerekli takip açıklaması doğrulanır.
18. Arıza giderilemediğinde gerekli bilgilerle rapor hazırlığı yapılabilir.
19. Teşhis yapılamadığında gerekçeli kayıt desteklenir.
20. Arıza bulunmayan servis görevinde zorunlu arıza teşhisi istenmez.
21. Başka teknisyenin görevine yetkisiz erişim engellenir.
22. Başka organizasyonun görevine erişim engellenir.
23. Geçersiz oturum reddedilir.
24. Eski taslak sürümü HTTP 409 ile reddedilir.
25. Başarısız kayıt işlemi atomik olarak geri alınır.
26. Taslak kaydetme görev durumunu değiştirmez.
27. İlerleme hesabı doğru çalışır.
28. CRM kapalıyken modül bağımsız olarak çalışır.
29. Mevcut bakım ve görev modülü testleri başarılı kalır.
30. Yeni migration izole test veritabanında başarıyla uygulanır.

Test sayısını yapay olarak artırmak yerine anlamlı senaryolar oluştur.

Mevcut testleri silme veya başarısız testleri geçici olarak devre dışı bırakma.

## 35. Flutter testleri

Mevcut unit ve widget test altyapısını kullan.

En az aşağıdaki senaryoları doğrula:

- Arıza görevinin doğru ekrana yönlendirilmesi.
- Servis görevinin doğru ekrana yönlendirilmesi.
- Bakım görevi yönlendirmesinin korunması.
- Gerçek görev bilgilerinin görüntülenmesi.
- Yükleniyor, hata ve boş durumlar.
- İlk inceleme seçimleri.
- Arıza teşhisi doğrulamaları.
- Arıza bulunmayan servis görevi davranışı.
- Müdahale seçimleri.
- Kontrol listesi ilerlemesi.
- Uygulanamaz gerekçesi.
- Kritik güvenlik kısıtlamaları.
- Müdahale sonucu.
- Ek müdahale alanlarının dinamik açılması.
- Taslak kaydetme.
- Kayıt hatasında veri kaybının önlenmesi.
- Kaydedilmemiş değişiklikler uyarısı.
- Kayıt çakışması.
- Alt navigasyon davranışı.
- Küçük ekran ve klavye uyumluluğu.
- Mevcut giriş ve bakım ekranlarının regresyon testleri.

`flutter analyze` çalıştır.

`flutter test` çalıştır.

Backend için mevcut Maven test komutlarını çalıştır.

## 36. Emülatör ve bilgisayar kaynaklarının kullanımı

Önceden onaylanan test ve süreç yönetimi kurallarına kesinlikle uy.

Bu aşamada:

- Emülatörü otomatik başlatma.
- Emülatörde otomatik giriş yapma.
- Kullanıcı adı veya parola yazma.
- Otomatik dokunma veya klavye işlemleri gerçekleştirme.
- Selenium, Appium veya benzeri yeni test araçları ekleme.
- Cihaz üzerinde otomatik uçtan uca test çalıştırma.

Mevcut unit, widget ve backend entegrasyon testlerini çalıştır.

Cihaz üzerindeki manuel kabul testi kullanıcı tarafından gerçekleştirilecektir.

## 37. Yerel test verileri

Manuel doğrulama için yerel geliştirme ortamında örnek bir arıza müdahalesi görevi hazırla.

Önerilen görev kodu:

`PDD-012-TEST`

Mümkünse servis kontrolü akışının da doğrulanabilmesi için ayrı bir test görevi oluştur:

`PDD-012-SERVICE-TEST`

Mevcut yerel saha personeli hesabını ve organizasyonunu kullan.

Test görevlerine uygun örnek kontrol listeleri ilişkilendir.

Test verileri:

- Yerel geliştirme ortamına özel olmalıdır.
- Tekrar çalıştırıldığında gereksiz kayıt üretmemelidir.
- Mevcut gerçek kayıtları değiştirmemelidir.
- Önceki PDD-011 test görevini bozmamalıdır.
- Üretim ortamında otomatik oluşturulmamalıdır.
- Parola veya JWT içermemelidir.

Mevcut örnek veri oluşturma yaklaşımını kullan.

Test görevlerini kullanıcıya sonuç raporunda bildir.

## 38. Süreç yönetimi

Geliştirme başlangıcında 8082 portunun durumunu kontrol et.

Kullanıcı tarafından başlatılmış mevcut backend süreçlerini izinsiz kapatma.

Kendi başlattığın geçici süreçlerin PID bilgilerini takip et.

Geliştirme veya test için başlattığın:

- Spring Boot süreçleri.
- Maven alt süreçleri.
- Geçici Java süreçleri.
- İzole PostgreSQL test süreçleri.
- Diğer geçici test süreçleri.

işlem tamamlandığında kapatılmalıdır.

Hata oluşması durumunda da süreç temizliği yapılmalıdır.

Ana PostgreSQL hizmetini durdurma.

Kullanıcının açık uygulamalarını kapatma.

İşlem sonunda 8082 portunu tekrar kontrol et.

Portu kullanan bir süreç varsa kaynağını belirle ve sonuç raporunda bildir.

Kendi başlattığın backend sürecini açık bırakma.

## 39. PDD dokümantasyonu

Mevcut dokümantasyon standardına uygun olarak aşağıdaki dizini oluştur veya güncelle:

`docs/modules/fault-service/`

Önerilen belgeler:

- `01-fault-service-overview.md`
- `02-fault-service-requirements.md`
- `03-fault-service-business-rules.md`
- `04-fault-service-api-contract.md`
- `05-fault-service-database-mapping.md`
- `06-fault-service-test-results.md`
- `07-fault-service-design-decisions.md`

Ayrıca aşağıdaki mevcut belgeleri gerektiği ölçüde güncelle:

- Proje README dosyası.
- Prompt indeksi.
- Sistem mimarisi.
- Gereksinim dokümanları.
- Gereksinim izlenebilirlik matrisi.
- ERD.
- Veri sözlüğü.
- Migration dokümantasyonu.
- Test dokümantasyonu.

Yeni gereksinimlere mevcut numaralandırma standardına uygun benzersiz kimlikler ver.

Her gereksinimin ilgili uygulama bileşeni ve test senaryosuyla ilişkisini kur.

Belgeler gerçekten geliştirilen işlevleri yansıtmalıdır.

Henüz tamamlanmamış işlemleri tamamlanmış olarak işaretleme.

Test sonuçlarını uydurma.

## 40. Bu aşamada geliştirilmeyecek işlemler

Aşağıdaki modülleri bu aşamaya dahil etme:

- Ayrıntılı Malzeme Yönetimi.
- Fotoğraf ve Belge Yönetimi.
- Ortak İşlem Özeti ekranı.
- Müşteri imzası.
- Yönetici onay ekranı.
- PDF servis raporu.
- Kontrol listesi şablon yönetimi.
- Stok yönetimi.
- Finans yönetimi.
- Çevrimdışı veri senkronizasyonu.
- CRM web entegrasyonu.
- Diğer yeni ana navigasyon ekranları.

Bu modüller için mevcut yapıyla uyumlu entegrasyon noktalarını koru.

Henüz geliştirilmeyen işlemler için sahte başarı davranışı oluşturma.

## 41. Karar gerektiren durumlar

Mevcut kodu ve veritabanını incelemeden varsayımsal iş kuralları oluşturma.

Bu promptta ve önceki PDD belgelerinde açıkça tanımlanmış kurallar için tekrar onay isteme.

Görsel düzen, ortak widget kullanımı ve teknik isimlendirme gibi düşük riskli uygulama kararlarını mevcut standartlara göre kendin ver.

Ancak aşağıdaki durumlarda kullanıcı onayı al:

- Mevcut görev durum geçişlerinin değiştirilmesi.
- Yeni ve önemli güvenlik iş kuralları.
- Kritik kontrol sonuçlarının farklı yorumlanması.
- Mevcut verilerin silinmesini gerektiren migration.
- Yetki kapsamının genişletilmesi.
- Mevcut mimariyle çelişen önemli değişiklikler.
- Güvenli şekilde gerçekleştirilemeyen son kontrollerin veri modeli ve rapor hazırlığı kuralları.
- Kullanıcının daha önce onayladığı bir iş kuralının değiştirilmesi.

Onaylanan ek kararları ayrı PDD promptu olarak arşivle.

Orijinal PDD-012 promptunu değiştirme.

## 42. Sonuç raporu

Geliştirme tamamlandığında Türkçe ve ayrıntılı bir sonuç raporu sun.

Raporda aşağıdaki başlıklar bulunmalıdır:

1. Tamamlanan işlevler.
2. Oluşturulan dosyalar.
3. Güncellenen dosyalar.
4. Backend API endpointleri.
5. Veritabanı değişiklikleri.
6. Flyway migration durumu.
7. Uygulanan iş kuralları.
8. Arıza ve servis görevleri arasındaki davranış farklılıkları.
9. Yetkilendirme ve organizasyon izolasyonu.
10. Backend test sonuçları.
11. Flutter test sonuçları.
12. Flutter analyze sonucu.
13. Mevcut modüllerin regresyon testleri.
14. Stitch görselinden farklı uygulanan tasarım kararları.
15. PDD dokümantasyonu.
16. Bilinen sınırlılıklar.
17. Sonraki aşamaya bırakılan işlemler.
18. Yerel test görevleri.
19. Süreç ve port kontrolü.
20. Manuel doğrulama adımları.
21. PDD-012 tamamlanma durumu.

Otomatik test sonuçlarıyla manuel kabul durumunu birbirinden ayır.

Cihaz üzerinde test yapılmadıysa yapılmış gibi raporlama.

Manuel kabul kullanıcı tarafından gerçekleştirilecektir.

## 43. Git işlemleri

Kullanıcı açıkça istemedikçe:

- Git commit oluşturma.
- Git push gerçekleştirme.
- Branch değiştirme.
- Remote değiştirme.
- Git geçmişini değiştirme.
- Kullanıcının mevcut değişikliklerini silme.

Geliştirme ve doğrulama işlemlerini yerel ortamda tamamla.

PDD-012 promptunu arşivleyerek mevcut projeyi incelemeye başla ve onaylanmış gereksinimler doğrultusunda Arıza ve Servis İşlemi modülünü geliştir.