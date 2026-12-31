# PDD-011 – Bakım İşlemi Ekranı ve Bakım Yönetimi Modülünün Geliştirilmesi

## 1. Proje bağlamı

Proje: ELEVORA Mobile – Asansör Bakım ve Teknik Servis Yönetimi

Proje dizini:

`C:\Mobil\ELEVORA Mobile`

Teknolojiler:

- Frontend: Flutter ve Dart
- Backend: Java 17 ve Spring Boot
- Veritabanı: PostgreSQL
- Veritabanı sürüm yönetimi: Flyway
- Kimlik doğrulama: JWT Access Token ve Refresh Token
- Backend portu: 8082
- Veritabanı: elevora_mobile_db

Proje Prompt Driven Development (PDD) yaklaşımıyla geliştirilmektedir.

Bu aşama PDD-011 olarak isimlendirilecektir.

Daha önce tamamlanan giriş, ana sayfa, görevlerim, görev detayı ve görev başlatma modüllerinin üzerine geliştirilecektir.

## 2. PDD dokümantasyon kuralları

Kodlama işlemine başlamadan önce bu promptun tamamını, hiçbir bölümünü değiştirmeden veya özetlemeden aşağıdaki dosyaya kaydet:

`prompts/Modules/Maintenance/011-maintenance-operation.md`

Mevcut prompt indeksini güncelle.

Bu prompt geliştirme sürecinin yeniden üretilebilmesi için saklanacaktır.

Tarafımdan ayrıca verilen Stitch tasarım görseli yalnızca görsel referans olarak kullanılacaktır.

- Stitch promptunu bu aşamada oluşturma.
- Stitch promptunu tahmin etme.
- Stitch promptunu dokümantasyona ekleme.
- Stitch tasarım promptları daha sonra tarafımdan toplu olarak eklenecektir.
- Geliştirme sırasında alınan teknik kararları ayrıca belgele.
- Bu promptta tanımlanmamış önemli iş kurallarıyla karşılaşırsan uygulamadan önce bana sor.
- Önceden onaylanan iş kurallarını kendiliğinden değiştirme.

## 3. Geliştirme öncesi mevcut sistemin analizi

Kod yazmadan önce aşağıdaki yapıları incele:

- Mevcut frontend mimarisi.
- Mevcut backend katmanlı mimarisi.
- PDD-001 ile PDD-010 arasındaki dokümantasyon.
- Gereksinim dokümanları.
- ERD ve veri sözlüğü.
- Flyway migration dosyaları.
- Görev entity, DTO, repository, service ve controller sınıfları.
- Görev durum geçişleri.
- Görev başlatma ve devam etme işlemleri.
- Mevcut kimlik doğrulama ve yetkilendirme yapısı.
- Organizasyon izolasyonu.
- Mevcut Flutter tema ve navigasyon yapısı.
- Bakım modülü için önceden oluşturulan veritabanı tabloları.

Özellikle aşağıdaki tabloların mevcut yapılarını incele:

- gorevler
- gorev_islem_gecmisi
- bakim_formlari
- kontrol_listeleri
- kontrol_listesi_maddeleri
- kontrol_listesi_cevaplari
- kullanilan_malzemeler
- saha_notlari
- saha_fotograflari
- musteri_imzalari
- onay_islemleri

Bu tabloların tamamını bu aşamada geliştirmek zorunda değilsin. Yalnızca PDD-011 kapsamındaki işlemler için gerekli olanları kullan.

Mevcut tabloları tekrar oluşturma.

Mevcut isimlendirme ve mimari standartlarını koru.

## 4. Bağımsız geliştirme kuralı

ELEVORA Mobile şu anda bağımsız bir mobil uygulama olarak geliştirilmektedir.

Bu aşamada:

- CRM web uygulamasına bağlanma.
- CRM backend kodlarını değiştirme.
- CRM veritabanına bağlanma.
- CRM API istekleri gerçekleştirme.
- CRM entegrasyonu geliştirme.
- Mevcut bağımsız kimlik doğrulama mekanizmasını değiştirme.

CRM entegrasyonu mobil uygulamanın geliştirilmesi tamamlandıktan sonra ayrı bir aşamada gerçekleştirilecektir.

Bütün bakım işlemleri mobil uygulamanın kendi backend ve PostgreSQL veritabanı üzerinden yürütülmelidir.

## 5. Tasarım referansı ve tasarım özgürlüğü

Tarafımdan verilen Stitch görselini incele.

Ancak görselin birebir kopyalanması zorunlu değildir.

Görselde bulunan herhangi bir bileşen:

- Mevcut proje mimarisine uygun değilse,
- Veritabanı yapısıyla çelişiyorsa,
- İş kurallarına aykırıysa,
- Mobil kullanılabilirliği olumsuz etkiliyorsa,
- Gereksiz tekrar oluşturuyorsa,
- Kullanıcı deneyimini zorlaştırıyorsa,

gerekçesini belgeleyerek daha uygun bir çözüm geliştir.

Öncelik sırası:

1. Güvenlik ve yetkilendirme.
2. Mevcut iş kuralları.
3. Veri bütünlüğü.
4. İşlevsellik.
5. Kullanıcı deneyimi.
6. Stitch görseline benzerlik.

Görseldeki örnek isimleri, görev numaralarını, ilerleme oranlarını, fotoğrafları veya bakım sonuçlarını uygulamaya sabit veri olarak yazma.

Bütün operasyonel veriler backend üzerinden dinamik olarak alınmalıdır.

## 6. Mevcut tasarım dilinin korunması

Önceki ekranların kurumsal tasarım bütünlüğünü koru.

Mevcut tema bileşenlerini yeniden kullan.

Temel renk paleti:

- Ana kurumsal renk: #102D4F
- İkincil kurumsal renk: #008F91
- Arka plan: #F5F7FA
- Kart arka planı: #FFFFFF
- İkincil metin: #64748B
- Kenarlık: #E2E8F0
- Başarı: #16A34A
- Uyarı: #D97706
- Hata: #DC2626
- Bilgilendirme: #2563EB

Mevcut tema sabitleri varsa yeni renk sabitleri oluşturarak tekrar etme.

Aşağıdaki özellikleri koru:

- Mevcut tipografi.
- Beyaz kart yüzeyleri.
- Yuvarlatılmış kart köşeleri.
- Çizgisel ikonlar.
- Türkçe kullanıcı arayüzü.
- Mevcut durum etiketleri.
- Mevcut beş sekmeli alt navigasyon.

Yeni bir tasarım sistemi oluşturma.

## 7. Bakım ekranına erişim

Bakım İşlemi ekranı Görev Detayı ekranıyla bağlantılı olmalıdır.

Mevcut Görevi Başlat işlemi başarılı olduğunda, görev bakım türündeyse kullanıcı Bakım İşlemi ekranına yönlendirilebilmelidir.

Devam eden bir bakım görevinde Göreve Devam Et işlemi aynı bakım kaydını açmalıdır.

Kurallar:

- Görev başlatma işlemi mevcut PDD-010 kurallarına göre gerçekleştirilmelidir.
- Açık durumdaki görev doğrudan başlatılamamalıdır.
- Atanmış görev başlatıldığında mevcut durum geçişi uygulanmalıdır.
- Başlatılmış bir görev tekrar başlatılmamalıdır.
- Teknisyen aynı anda birden fazla aktif göreve sahip olabilir.
- Yeni bir görevin başlatılması diğer görevlerin durumunu değiştirmemelidir.
- Bakım ekranı açılırken görev türü doğrulanmalıdır.
- Arıza ve servis görevleri bakım ekranına yanlışlıkla yönlendirilmemelidir.
- Kullanıcının göreve erişim ve düzenleme yetkisi backend tarafından doğrulanmalıdır.

Mevcut rol ve görev sahipliği kurallarını koru.

## 8. Ekranın genel yapısı

Bakım İşlemi ekranında aşağıdaki bölümler bulunmalıdır:

1. Üst uygulama çubuğu.
2. Aktif bakım görevi özet kartı.
3. Bakım süresi.
4. Bakım ilerlemesi.
5. Bakım kontrol listesi.
6. Tespit edilen uygunsuzluklar.
7. Yapılan bakım işlemleri.
8. Teknisyen açıklamaları.
9. Bakım fotoğrafları özeti.
10. Kullanılan malzemeler özeti.
11. Genel bakım değerlendirmesi.
12. Ek müdahale ihtiyacı.
13. Kayıt durumu.
14. Sabit işlem butonları.
15. Sabit alt navigasyon çubuğu.

Ana içerik dikey olarak kaydırılabilir olmalıdır.

Bütün bölümleri tek ekran yüksekliğine sığdırmaya çalışma.

Tekrar kullanılabilir widget bileşenleri oluştur.

## 9. Üst uygulama çubuğu

Mevcut AppBar tasarımını kullan.

İçerik:

- Geri dönüş oku.
- Bakım İşlemi başlığı.
- Mevcut bildirim ikonu ve varsa bildirim göstergesi.

Geri dönüş işlemi Görev Detayı ekranına yönlendirmelidir.

Kaydedilmemiş değişiklikler varsa doğrudan çıkış yapılmamalıdır.

Henüz geliştirilmeyen bildirim modülü için sahte bildirim verisi oluşturma.

## 10. Aktif bakım görevi özet kartı

Backend üzerinden alınan aşağıdaki bilgileri göster:

- Görev türü.
- Görev numarası.
- Müşteri adı.
- Asansör adı.
- Asansör numarası.
- Atanmış teknisyen.
- Görev durumu.
- Görev önceliği.

Mevcut veri modelinde bulunmayan bilgileri uydurma.

Görev Detayı ekranındaki bütün bilgileri tekrar gösterme.

Teknisyenin hangi görev ve asansör üzerinde çalıştığını kolayca anlayabileceği kompakt bir kart oluştur.

## 11. Bakım süresi

Bakım süresi kartında aşağıdaki bilgiler bulunmalıdır:

- Gerçek başlangıç tarihi ve saati.
- Geçen süre.
- Planlanan süre, mevcut veri modelinde bulunuyorsa.

Geçen süre HH:mm:ss biçiminde gösterilebilir.

Kurallar:

- Başlangıç zamanı backend tarafından kaydedilmiş gerçek görev başlangıç zamanından alınmalıdır.
- Kullanıcı başlangıç zamanını manuel olarak değiştirememelidir.
- Ekran yeniden açıldığında süre sıfırlanmamalıdır.
- Uygulama yeniden başlatıldığında doğru süre hesaplanmalıdır.
- Farklı görevlerin süreleri birbirinden bağımsız olmalıdır.
- Süreyi güncellemek için her saniye backend isteği gönderme.
- Flutter timer kaynaklarını ekran kapatıldığında temizle.
- Zaman dilimi ve tarih dönüşümlerinde mevcut proje standartlarını kullan.

Gösterilen süre, görevin başlangıcından itibaren geçen toplam süreyi ifade etmelidir. Fiilî çalışma süresi veya personel mesai süresi olarak değerlendirilmemelidir.

Bu aşamada yeni bir duraklatma veya mesai takip sistemi geliştirme.

## 12. Bakım formunun oluşturulması ve devam ettirilmesi

Bakım görevi için mevcut bakım formu varsa onu getir.

Bakım formu henüz oluşturulmamışsa mevcut veri modeli ve iş kurallarına uygun şekilde oluşturulmasını sağla.

Kurallar:

- Ekranın tekrar açılması yeni bir bakım formu oluşturmamalıdır.
- Aynı görev için yanlışlıkla mükerrer aktif bakım formu oluşturulmamalıdır.
- Eş zamanlı isteklerde veri bütünlüğü korunmalıdır.
- Önceden kaydedilmiş cevaplar ve açıklamalar geri yüklenmelidir.
- Bakım formu doğru görev ve organizasyonla ilişkilendirilmelidir.
- Mevcut form revizyonu veya onay kuralları varsa korunmalıdır.

Bakım formu oluşturma işlemi için mevcut mimariye uygun, güvenli ve tekrar çağrılabilir bir backend mekanizması geliştir.

## 13. Dinamik bakım kontrol listesi

Bakım kontrol listesi veritabanından alınmalıdır.

Kontrol maddelerini Flutter koduna sabit olarak yazma.

Kontrol listesi kategorileri mevcut veri modeline göre dinamik oluşturulmalıdır.

Örnek kategoriler:

### Mekanik Kontroller

- Kabin ve kat kapılarının kontrolü.
- Ray ve kılavuz sistemlerinin kontrolü.
- Halat veya taşıyıcı sistemin kontrolü.

### Elektriksel Kontroller

- Kontrol panosunun kontrolü.
- Kapı sensörlerinin kontrolü.
- Elektrik bağlantılarının kontrolü.

### Güvenlik Kontrolleri

- Acil durum alarm sisteminin kontrolü.
- Güvenlik tertibatlarının kontrolü.

### Genel Bakım ve Temizlik

- Kuyu ve makine dairesinin genel kontrolü.
- Temizlik ve yağlama işlemlerinin değerlendirilmesi.

Bu maddeler yalnızca geliştirme ve test için kullanılabilecek temsili örneklerdir. Yetkili teknik bakım prosedürü veya mevzuata uygun eksiksiz bir güvenlik kontrol listesi olarak değerlendirilmemelidir.

Mevcut veritabanında uygun kontrol listesi yoksa:

- Mevcut şablon modelini incele.
- Test ve geliştirme için uygun örnek kontrol listesi oluşturma yöntemini belirle.
- Organizasyon izolasyonunu koru.
- Üretim ortamına otomatik olarak sahte bakım kayıtları ekleme.
- Şablon seçimi için önemli bir iş kuralı eksikse bana sor.

Her kategori açılıp kapanabilmelidir.

Kategori başlığında:

- Kategori adı.
- Kategori ikonu.
- Tamamlanan madde sayısı.
- Toplam madde sayısı.

bulunmalıdır.

## 14. Kontrol maddesi sonuçları

Her kontrol maddesi için aşağıdaki sonuçlar seçilebilmelidir:

- Uygun.
- Uygunsuz.
- Uygulanamaz.

Mevcut backend enum değerleri ve veri modeli ile uyumlu çalış.

Kurallar:

- Her kontrol maddesi yalnızca bir sonuç alabilir.
- Yeni bakım formunda hiçbir madde varsayılan olarak uygun seçilmemelidir.
- Cevaplanmamış maddeler bekleyen olarak gösterilmelidir.
- Teknisyen düzenleme yetkisi bulunan formdaki cevaplarını değiştirebilmelidir.
- Her cevap doğru kontrol listesi maddesiyle ilişkilendirilmelidir.
- Başka bir göreve veya organizasyona ait kontrol maddesi için cevap oluşturulamamalıdır.
- Uygulanamaz seçeneği yalnızca ilgili madde için izin verilen iş kuralları kapsamında kullanılmalıdır.
- Zorunlu bir maddenin uygulanamaz seçilmesi halinde gerekçe alınmalıdır.
- Uygunsuz sonuçlar için açıklama alınmalıdır.

Eksik bilgiler taslak olarak saklanabilir. Ancak işlem özeti aşamasına geçmeden önce bütün zorunlu doğrulamalar sağlanmalıdır.

## 15. Bakım ilerlemesi

Bakım ilerlemesini dinamik olarak hesapla.

İlerleme oranı:

Cevaplanan kontrol maddesi sayısı / Toplam kontrol maddesi sayısı × 100

Aşağıdaki sayıları ayrı ayrı göster:

- Uygun.
- Uygunsuz.
- Uygulanamaz.
- Bekleyen.

Uygulanamaz olarak geçerli şekilde değerlendirilen maddeler ilerleme hesabına dahil edilmelidir.

Kontrol listesi boşsa yüzde sıfıra bölme hatası oluşmamalıdır. Boş listeyi tamamlanmış bakım olarak değerlendirme.

İlerleme oranı ile güvenlik değerlendirmesini birbirine karıştırma.

%100 ilerleme, bütün maddelerin cevaplandığını gösterir. Asansörün güvenli olduğunu göstermez.

Backend, işlem özeti aşamasına hazır olma durumunu kendi doğrulamalarıyla belirlemelidir.

Frontend hesaplamasına güvenerek güvenlik veya tamamlanma kararı verme.

## 16. Uygunsuzluk kayıtları

Bir kontrol maddesi Uygunsuz seçildiğinde ilgili maddenin altında ek alanlar açılmalıdır.

### Tespit edilen sorun

- Çok satırlı açıklama alanı.
- İşlem özeti öncesinde zorunlu.

### Uygunsuzluk seviyesi

- Düşük.
- Orta.
- Yüksek.
- Kritik.

### Müdahale durumu

- Giderildi.
- Geçici müdahale yapıldı.
- Ek müdahale gerekli.

### Kanıt fotoğrafları

Mevcut fotoğraf kayıtlarıyla ilişkilendirilebilecek bir özet alanı oluştur.

Ayrıntılı fotoğraf yükleme modülü bu aşamanın kapsamı dışındadır.

Uygunsuzluk alanlarını mevcut veritabanı yapısıyla uyumlu biçimde sakla.

Kritik uygunsuzluk bulunduğunda belirgin bir uyarı göster.

Kritik veya giderilmemiş güvenlik uygunsuzluklarıyla çelişen genel bakım değerlendirmelerine izin verilmemelidir. Mevcut gereksinimlerde bu durumun kesin eşlemesi tanımlanmamışsa uygulamadan önce bana sor.

Uygunsuzluk sonucunun başka bir sonuca değiştirilmesi durumunda eski uygunsuzluk verilerinin nasıl saklanacağı konusunda mevcut geçmiş ve revizyon kurallarını incele. Önemli verileri sessizce silme.

## 17. Tespit edilen uygunsuzluklar özeti

Kontrol listesinde uygunsuz olarak işaretlenen maddelerden otomatik bir özet oluştur.

Her kayıtta:

- Kontrol maddesi adı.
- Sorun açıklaması.
- Uygunsuzluk seviyesi.
- Müdahale durumu.

gösterilmelidir.

İlgili kayda dokunulduğunda kontrol listesinde ilgili maddeye yönlendirme yapılabilmelidir.

Teknisyenden aynı açıklamayı ikinci kez girmesini isteme.

Uygunsuzluk bulunmadığında:

“Şu ana kadar uygunsuzluk kaydedilmedi.”

mesajını göster.

Kontrol listesi tamamlanmadan kesin güvenlik uygunluğu mesajı gösterme.

## 18. Yapılan bakım işlemleri

Teknisyenin gerçekleştirdiği bakım işlemlerini kaydedebileceği bir bölüm oluştur.

Örnek seçenekler:

- Genel mekanik kontrol yapıldı.
- Elektriksel kontroller gerçekleştirildi.
- Kapı sistemleri kontrol edildi.
- Temizlik işlemi yapıldı.
- Yağlama işlemi yapıldı.
- Gerekli ayarlamalar gerçekleştirildi.
- Güvenlik kontrolleri gerçekleştirildi.
- Fonksiyon testleri gerçekleştirildi.

Çoklu seçim desteklenmelidir.

Ayrıca:

“Diğer yapılan işlemler”

metin alanı bulunmalıdır.

Kontrol listesi sonuçları ile yapılan bakım işlemleri farklı bilgiler olarak tutulmalıdır.

Bir kontrol maddesinin uygun seçilmesi, ilgili bakım işleminin otomatik olarak yapıldığı anlamına gelmemelidir.

Hiçbir bakım işlemini varsayılan olarak tamamlanmış gösterme.

Mevcut veri modelinde uygun bir yapı varsa onu kullan. Gereksiz yeni tablolar oluşturma.

## 19. Teknisyen açıklamaları

Teknisyenin bakım sırasında yaptığı gözlemleri kaydedebileceği çok satırlı bir metin alanı oluştur.

Yer tutucu:

“Bakım sırasında yapılan işlemleri, gözlemlerinizi ve gerekli açıklamaları yazınız...”

Özellikler:

- Karakter sayacı.
- Uygun maksimum karakter sınırı.
- Backend ve frontend tarafında aynı doğrulama kuralları.
- Kaydedilmiş açıklamaların yeniden yüklenmesi.
- Mobil klavye açıkken kullanılabilirlik.

Mevcut veritabanı alanının karakter sınırını incele. Tanımlanmış bir sınır yoksa 1000 karakteri başlangıç sınırı olarak değerlendir ve kararını belgele.

## 20. Bakım fotoğrafları özeti

Bakım görevine ait mevcut fotoğraf kayıtlarını gösterebilecek kompakt bir bölüm oluştur.

Örnek kategoriler:

- Bakım öncesi.
- Bakım sırasında.
- Bakım sonrası.
- Uygunsuzluk fotoğrafı.

Fotoğraf bulunmadığında uygun boş durum mesajı göster.

Mevcut fotoğraf kayıtları varsa gerçek verileri kullan.

Bu aşamada:

- Kamera entegrasyonu geliştirme.
- Galeri entegrasyonu geliştirme.
- Dosya yükleme altyapısı geliştirme.
- Ayrıntılı fotoğraf yönetimi ekranı oluşturma.
- Sahte fotoğraf kayıtları oluşturma.

Fotoğraf Ekle işlemi için sonraki modülle genişletilebilecek bir bağlantı noktası hazırla.

Henüz geliştirilmeyen işlemi çalışıyormuş gibi gösterme. Kullanıcıya açık bir şekilde bu işlevin henüz kullanılamadığını belirt.

## 21. Kullanılan malzemeler özeti

Bakım görevi kapsamında kullanılan malzemelerin özetini gösterecek bir kart oluştur.

Mevcut kayıtlar için:

- Malzeme adı.
- Miktar.
- Ölçü birimi.

bilgilerini göster.

Malzeme bulunmadığında:

“Henüz kullanılan malzeme kaydedilmedi.”

mesajını göster.

Kayıt bulunmaması ile gerçekten malzeme kullanılmaması aynı durum olarak değerlendirilmemelidir.

Bu aşamada:

- Ayrıntılı malzeme ekleme ekranı geliştirme.
- Stok yönetimi geliştirme.
- Satın alma işlemleri geliştirme.
- Finansal maliyet hesaplama.
- CRM stok entegrasyonu geliştirme.

Sonraki malzeme yönetimi modülüne uygun genişletilebilir bir yapı oluştur.

## 22. Genel bakım değerlendirmesi

Teknisyen aşağıdaki değerlendirmelerden birini seçebilmelidir:

- Uygun.
- Ek müdahale gerekli.
- Kullanıma uygun değil.

Seçenekler açıklayıcı metinlerle desteklenmelidir.

Kurallar:

- Varsayılan değerlendirme seçilmemelidir.
- Zorunlu kontrol maddeleri tamamlanmadan genel değerlendirme kesinleştirilmemelidir.
- Uygunsuzluklar ile genel değerlendirme arasındaki tutarlılık backend tarafından kontrol edilmelidir.
- Genel değerlendirme, kontrol listesinin ilerleme yüzdesinden otomatik olarak üretilmemelidir.
- Teknisyenin değerlendirmesi resmi periyodik muayene sonucu, yasal uygunluk belgesi veya güvenlik sertifikası olarak sunulmamalıdır.
- Bu değerlendirme tek başına asansörün yeniden kullanıma açılması anlamına gelmemelidir.

Bu bölüm saha bakım raporunun bir parçasıdır.

## 23. Ek müdahale ihtiyacı

Aşağıdaki seçeneği oluştur:

“Ek servis veya arıza müdahalesi gerekiyor.”

Seçildiğinde aşağıdaki alanlar açılmalıdır:

- Ek müdahale açıklaması.
- Önerilen öncelik.
- Önerilen müdahale tarihi.

Bu bilgiler bakım raporuyla ilişkilendirilmelidir.

Teknisyen bu işlem aracılığıyla:

- Yeni görev oluşturamamalı.
- Başka personele görev atayamamalı.
- Mevcut görevin önceliğini değiştirememeli.

Bu alan yalnızca ek müdahale ihtiyacının yöneticiye iletilmesine hazırlık amacı taşımaktadır.

Bu aşamada otomatik yeni görev oluşturma mekanizması geliştirme.

## 24. Taslak kaydetme

Taslak Kaydet butonu gerçek backend işlemi gerçekleştirmelidir.

Aşağıdaki bilgiler taslak olarak saklanabilmelidir:

- Kontrol listesi cevapları.
- Uygunsuzluk bilgileri.
- Yapılan bakım işlemleri.
- Diğer bakım işlemleri.
- Teknisyen açıklamaları.
- Genel bakım değerlendirmesi.
- Ek müdahale bilgileri.

Taslak kayıt sırasında bütün zorunlu maddelerin tamamlanmış olması şart değildir.

Ancak geçersiz enum değerleri, yetkisiz kayıtlar ve veri bütünlüğüne aykırı bilgiler kabul edilmemelidir.

Kurallar:

- Taslak kaydetme görevi tamamlamamalıdır.
- Görev yönetici onayına gönderilmemelidir.
- Görevin mevcut düzenlenebilir aktif durumu korunmalıdır.
- Başlangıç zamanı değiştirilmemelidir.
- Aynı bakım formu güncellenmelidir.
- Birden fazla aktif görevin taslak verileri birbirine karışmamalıdır.
- Kaydetme işlemleri transaction bütünlüğü içinde gerçekleştirilmelidir.
- Eş zamanlı düzenlemelerde eski verinin yeni veriyi sessizce ezmesi engellenmelidir.
- Başarısız kayıt işlemi kullanıcıya başarılı olarak gösterilmemelidir.
- Kaydetme sırasında butonun tekrar tekrar tetiklenmesi önlenmelidir.

Kayıt durumu göstergeleri:

- Kaydedilmemiş değişiklikler var.
- Kaydediliyor...
- Tüm değişiklikler kaydedildi.
- Kaydetme başarısız oldu.

Son başarılı kayıt zamanını göster.

Uygulama yeniden açıldığında backend üzerinde saklanan son başarılı taslak yüklenmelidir.

Bu aşamada kapsamlı çevrimdışı senkronizasyon sistemi geliştirme.

## 25. İşlem özetine geçiş

Alt işlem alanında iki buton bulunmalıdır:

- Taslak Kaydet.
- İşlem Özetine Geç.

İşlem Özetine Geç işlemi için aşağıdaki koşullar doğrulanmalıdır:

- Geçerli bir bakım formu bulunması.
- Zorunlu kontrol maddelerinin değerlendirilmiş olması.
- Uygunsuzluk açıklamalarının doldurulmuş olması.
- Zorunlu uygunsuzluk bilgilerinin tamamlanmış olması.
- Uygulanamaz seçilen zorunlu maddeler için gerekçe bulunması.
- Zorunlu bakım bilgilerinin tamamlanmış olması.
- Genel bakım değerlendirmesinin yapılmış olması.
- Genel değerlendirme ile kontrol sonuçlarının tutarlı olması.
- Ek müdahale seçilmişse zorunlu takip bilgilerinin doldurulmuş olması.

Frontend kullanıcıya eksik bilgileri anlaşılır şekilde göstermelidir.

Backend tarafında da bağımsız doğrulama yapılmalıdır.

İşlem özetine hazır olma doğrulaması görevin durumunu değiştirmemelidir.

Bu aşamada İşlem Özeti ekranını veya imza ekranını geliştirme.

Gelecekte kullanılacak navigasyon bağlantısını hazırla. Henüz geliştirilmeyen ekran için sahte tamamlanma işlemi gerçekleştirme.

## 26. Kaydedilmemiş değişikliklerin korunması

Kullanıcı bakım ekranında değişiklik yaptıktan sonra aşağıdaki işlemlerden birini gerçekleştirirse uyarı göster:

- Geri dönüş oku.
- Android sistem geri tuşu.
- Alt navigasyon sekmeleri.
- Başka bir ekrana yönlendiren işlem.

Uyarı başlığı:

“Kaydedilmemiş Değişiklikler”

Seçenekler:

- İşleme Dön.
- Kaydet ve Çık.
- Kaydetmeden Çık.

Kaydet ve Çık seçeneğinde backend kaydı başarılı olmadan ekrandan ayrılma.

Kaydetme başarısız olursa kullanıcı bakım ekranında kalmalıdır.

Kaydetmeden Çık yalnızca son başarılı kayıttan sonraki kaydedilmemiş değişiklikleri iptal etmelidir.

Önceden kaydedilmiş bakım verilerini silmemelidir.

## 27. Alt navigasyon

Mevcut beş sekmeli navigasyon yapısını koru:

1. Ana Sayfa.
2. Görevler.
3. Takvim.
4. Müşteriler.
5. Ayarlar.

Bakım İşlemi ekranı Görevler bölümünün alt ekranıdır.

Görevler sekmesi aktif görünmelidir.

Yeni bir navigasyon çubuğu oluşturma.

Mevcut ortak navigasyon bileşenini yeniden kullan.

Taslak Kaydet ve İşlem Özetine Geç butonları alt navigasyonun üzerinde bulunmalıdır.

Ana içerik kaydırıldığında alt navigasyon ve işlem alanı sabit kalmalıdır.

Son içerik kartının sabit butonların altında kalmasını engelle.

Küçük ekranlarda ve klavye açıkken kullanılabilirliği koru.

## 28. Backend geliştirme

Mevcut katmanlı mimariye uygun çalış.

Gerekli olduğu ölçüde:

- Entity.
- Enum.
- Repository.
- Service.
- Service implementation.
- Controller.
- Request DTO.
- Response DTO.
- Mapper.
- Validation.
- Exception handling.

bileşenlerini oluştur veya mevcut bileşenleri genişlet.

Entity nesnelerini doğrudan API cevabı olarak döndürme.

Mevcut REST API isimlendirme standartlarını koru.

Aşağıdaki işlevler için gerekli API sözleşmelerini oluştur:

- Bakım ekranı verilerinin getirilmesi.
- Bakım formunun güvenli oluşturulması veya mevcut formun getirilmesi.
- Dinamik kontrol listesinin getirilmesi.
- Kaydedilmiş bakım cevaplarının getirilmesi.
- Bakım taslağının kaydedilmesi.
- Bakım ilerlemesinin hesaplanması.
- Uygunsuzluk özetinin getirilmesi.
- İşlem özetine hazır olma durumunun doğrulanması.

Gereksiz sayıda endpoint oluşturma.

GET isteklerini veri değiştirmek için kullanma.

Mevcut hata cevap formatını ve HTTP durum kodlarını koru.

## 29. Veritabanı ve Flyway kuralları

Öncelikle mevcut 22 uygulama tablosunu ve uygulanmış migration dosyalarını incele.

Mevcut veritabanı tasarımıyla çözülebilen işlemler için yeni tablo oluşturma.

Gerçekten gerekli olduğunda yeni Flyway migration oluştur.

Kurallar:

- Uygulanmış migration dosyalarını değiştirme.
- Migration numarasını mevcut son sürüme göre belirle.
- Mevcut kayıtları silme.
- Veritabanını sıfırlama.
- DROP DATABASE veya Flyway Clean çalıştırma.
- Hibernate ddl-auto değerini create veya update yapma.
- Foreign key ilişkilerini koru.
- Organizasyon izolasyonunu koru.
- Gerekli UNIQUE ve CHECK kısıtlarını değerlendir.
- Veri bütünlüğünü yalnızca frontend doğrulamasına bırakma.

Veritabanı şemasında değişiklik yapılırsa:

- ERD.
- Veri sözlüğü.
- Migration dokümantasyonu.
- Gereksinim izlenebilirlik dokümanı.

güncellenmelidir.

## 30. Yetkilendirme ve organizasyon izolasyonu

Mevcut COMPANY_ADMIN ve FIELD_PERSONNEL rollerini koru.

Teknisyen yalnızca kendisine atanmış ve düzenleme yetkisine sahip olduğu bakım görevlerini düzenleyebilmelidir.

Yönetici işlemlerinde mevcut rol bazlı erişim kurallarını koru.

Özellikle:

- Başka organizasyonun görevine erişilememelidir.
- Başka teknisyene ait görev yetkisiz şekilde düzenlenememelidir.
- Request içerisinde gönderilen organizasyon kimliğine güvenilmemelidir.
- Organizasyon ve kullanıcı bilgileri doğrulanmış kimlik bağlamından alınmalıdır.
- Başka bakım formunun ID değeri kullanılarak veri değiştirilememelidir.
- Başka göreve ait kontrol maddesi veya cevap kaydı değiştirilememelidir.
- Tamamlanmış, kapatılmış, iptal edilmiş veya onay sürecindeki görevler yetkisiz şekilde düzenlenememelidir.
- Mevcut düzeltme ve revizyon kuralları değiştirilmemelidir.
- Yetkisiz işlemler frontend ve backend seviyesinde engellenmelidir.

Teknisyene yönetici yetkisi kazandıracak yeni bir işlem ekleme.

## 31. Flutter geliştirme kuralları

Mevcut frontend klasör yapısını koru.

Gerekli model, service, repository, provider, screen ve widget bileşenlerini mevcut mimariye uygun oluştur.

Ekran için aşağıdaki durumları destekle:

- Loading.
- Başarılı veri yükleme.
- Boş kontrol listesi.
- Backend bağlantı hatası.
- Yetki hatası.
- Kaydetme hatası.
- Kaydedilmemiş değişiklikler.
- Düzenlenebilir form.
- Salt okunur form, mevcut erişim kuralları izin veriyorsa.

Ek kurallar:

- Gereksiz rebuild işlemlerini önle.
- TextEditingController kaynaklarını dispose et.
- Timer kaynaklarını temizle.
- Asenkron işlemlerden sonra widget yaşam döngüsünü kontrol et.
- Kullanıcıya aynı hata mesajını sürekli gösterme.
- Mevcut JWT ve refresh mekanizmasını yeniden kullan.
- Giriş ekranını değiştirme.
- Otomatik test hesabı giriş mekanizması ekleme.
- Kullanıcı bilgilerini veya parolalarını kaynak koduna yazma.
- Mevcut oturum ve giriş ekranı davranışlarını bozma.

## 32. Test stratejisi

Mevcut test altyapısını kullan.

Bu aşamada gereksiz ağır test araçları veya yeni otomasyon bağımlılıkları ekleme.

Selenium kullanma.

Öncelikle backend unit ve integration testleri ile Flutter unit ve widget testleri gerçekleştir.

Test verilerini mümkün olduğunca izole ortamlarda kullan.

Gerçek geliştirme veritabanındaki kullanıcı kayıtlarını veya görevleri değiştirme.

### Backend test senaryoları

En az aşağıdaki senaryoları doğrula:

1. Yetkili teknisyenin bakım formuna erişmesi.
2. Bakım formunun güvenli oluşturulması.
3. Mevcut bakım formunun tekrar açılması.
4. Mükerrer bakım formu oluşmaması.
5. Kontrol listesinin dinamik getirilmesi.
6. Kontrol maddesi cevabının kaydedilmesi.
7. Geçersiz kontrol sonucu değerinin reddedilmesi.
8. Uygunsuzluk bilgilerinin kaydedilmesi.
9. Uygulanamaz gerekçesinin doğrulanması.
10. Eksik bakım formunun taslak olarak kaydedilebilmesi.
11. Taslak kaydın tekrar yüklenebilmesi.
12. Taslak kaydın görev durumunu değiştirmemesi.
13. Görev başlangıç zamanının korunması.
14. Bakım ilerlemesinin doğru hesaplanması.
15. Boş kontrol listesinin güvenli yönetilmesi.
16. Uygunsuzluk özetinin doğru oluşturulması.
17. Eksik formun işlem özeti doğrulamasından geçememesi.
18. Geçerli formun işlem özeti doğrulamasından geçmesi.
19. İşlem özeti doğrulamasının görev durumunu değiştirmemesi.
20. Başka organizasyona ait göreve erişimin engellenmesi.
21. Başka teknisyene ait görevin yetkisiz düzenlenememesi.
22. Başka göreve ait kontrol maddesi cevabının reddedilmesi.
23. Yetkisiz görev durumlarında düzenlemenin engellenmesi.
24. Birden fazla aktif bakım görevinin verilerinin birbirinden bağımsız olması.
25. Başarısız kayıt işleminde veri bütünlüğünün korunması.
26. Eş zamanlı veya tekrarlanan kayıt isteklerinin güvenli yönetilmesi.

### Flutter test senaryoları

En az aşağıdaki senaryoları doğrula:

1. Bakım ekranının doğru görevle açılması.
2. Loading durumunun gösterilmesi.
3. Backend hata durumunun gösterilmesi.
4. Boş kontrol listesinin gösterilmesi.
5. Kontrol kategorilerinin açılıp kapanması.
6. Kontrol sonucu seçiminin çalışması.
7. Uygunsuzluk alanlarının dinamik açılması.
8. Uygulanamaz gerekçe alanının açılması.
9. İlerleme göstergesinin güncellenmesi.
10. Uygunsuzluk özetinin güncellenmesi.
11. Taslak kaydetme işlemi.
12. Kaydetme başarısız olduğunda hata gösterilmesi.
13. Önceden kaydedilmiş cevapların yüklenmesi.
14. Eksik formda işlem özeti butonunun engellenmesi.
15. Kaydedilmemiş değişiklik uyarısının çalışması.
16. Kaydet ve Çık işleminin başarılı kayıt beklemesi.
17. Alt navigasyonda Görevler sekmesinin aktif olması.
18. Küçük ekranlarda taşma oluşmaması.
19. Mobil klavye açıkken form alanlarının erişilebilir olması.
20. Timer ve controller kaynaklarının doğru temizlenmesi.

Test senaryolarını mevcut mimariye göre uygun test seviyelerine dağıt.

Testlerin gerçekten çalıştırılması ve sonuçlarının raporlanması zorunludur.

## 33. Bilgisayar kaynakları ve süreç yönetimi

Daha önce yaşanan port çakışmalarının ve gereksiz açık kalan süreçlerin tekrar oluşmasını engelle.

Kurallar:

- Backend başlatmadan önce 8082 portunu kontrol et.
- Aynı backend uygulamasını birden fazla kez başlatma.
- Test amacıyla başlattığın süreçlerin PID değerlerini takip et.
- İşlem tamamlandığında yalnızca kendi başlattığın geçici süreçleri güvenli şekilde kapat.
- Kullanıcı tarafından başlatılmış süreçleri izinsiz kapatma.
- CRM backend portu olan 8081'e müdahale etme.
- PostgreSQL servisini kapatma.
- Gereksiz yere yeni Android emülatörü başlatma.
- Kullanıcıya ait açık emülatörü izinsiz kapatma.
- Gereksiz APK derleme ve yükleme işlemlerini tekrarlama.
- Emülatör depolama alanı yetersizse kullanıcı verilerini izinsiz silme.
- Test amacıyla oluşturulan geçici kaynakları temizle.
- Testler tamamlandıktan sonra kendi başlattığın backend süreçlerinin kapatıldığını doğrula.

Fiziksel emülatör üzerinde otomatik giriş veya uzun süreli UI otomasyonu gerçekleştirme.

Görsel kontrol için mevcut emülatör üzerinde kısa ve kontrollü doğrulama yapılabilir. Ayrıntılı cihaz kontrolünü ben gerçekleştireceğim.

## 34. Dokümantasyon

Mevcut dokümantasyon düzenini inceleyerek bakım modülüne ait uygun bir klasör oluştur.

Önerilen yapı:

`docs/modules/maintenance/`

Aşağıdaki dokümanları oluştur:

- `01-maintenance-operation-requirements.md`
- `02-maintenance-operation-architecture.md`
- `03-maintenance-business-rules.md`
- `04-maintenance-api-contract.md`
- `05-maintenance-database-mapping.md`
- `06-maintenance-test-results.md`
- `07-maintenance-design-decisions.md`

Mevcut dokümantasyon isimlendirme standardı farklıysa onunla uyumlu çalış.

Dokümanlarda aşağıdaki bilgiler bulunmalıdır:

- Modülün amacı.
- Kullanıcı rolleri.
- Kullanım senaryoları.
- Ekran bileşenleri.
- Backend mimarisi.
- API sözleşmeleri.
- Veritabanı ilişkileri.
- İş kuralları.
- Durum geçişleri.
- Yetkilendirme kuralları.
- Veri doğrulama kuralları.
- Hata senaryoları.
- Test senaryoları ve gerçek sonuçları.
- Stitch görselinden farklı uygulanan tasarım kararları.
- Bilinen sınırlılıklar.
- Sonraki modüllere bırakılan işlevler.

Ayrıca mevcut:

- README.
- Prompt indeksi.
- Gereksinim izlenebilirlik matrisi.
- İlgili mimari dokümanlar.

güncellenmelidir.

Mevcut gereksinim numaralarını koru. Yeni gereksinim gerekiyorsa mevcut numaralandırma sistemine uygun ekle.

## 35. Bu aşamanın kapsamı dışında kalan işlemler

Aşağıdaki modülleri henüz geliştirme:

- Arıza ve Servis İşlemi ekranı.
- Ayrıntılı Fotoğraf ve Belge Ekleme ekranı.
- Kamera ve galeri entegrasyonu.
- Ayrıntılı Kullanılan Malzemeler ekranı.
- Stok yönetimi.
- İşlem Özeti ekranı.
- Müşteri imzası.
- Teknisyen imzası.
- Yönetici onayı.
- PDF bakım raporu.
- Çevrimdışı senkronizasyon.
- CRM entegrasyonu.

Bu modüller için gerekli genişletme noktalarını oluşturabilirsin ancak tamamlanmamış işlevleri çalışıyormuş gibi gösterme.

## 36. Kabul kriterleri

PDD-011 aşağıdaki koşullar sağlandığında tamamlanmış kabul edilecektir:

- Bakım ekranı mevcut tasarım diliyle uyumludur.
- Görev Detayı ekranıyla doğru bağlantı kurulmuştur.
- Gerçek görev bilgileri gösterilmektedir.
- Bakım süresi doğru hesaplanmaktadır.
- Kontrol listesi dinamik olarak yüklenmektedir.
- Kontrol sonuçları kaydedilebilmektedir.
- Uygunsuzluk bilgileri kaydedilebilmektedir.
- Bakım ilerlemesi doğru hesaplanmaktadır.
- Yapılan bakım işlemleri kaydedilebilmektedir.
- Teknisyen açıklamaları kaydedilebilmektedir.
- Genel bakım değerlendirmesi kaydedilebilmektedir.
- Ek müdahale ihtiyacı kaydedilebilmektedir.
- Taslak kayıtlar kalıcıdır.
- Ekran yeniden açıldığında kayıtlar geri yüklenmektedir.
- Taslak kayıt görev durumunu değiştirmemektedir.
- İşlem özeti öncesi doğrulamalar çalışmaktadır.
- Kaydedilmemiş değişiklikler korunmaktadır.
- Organizasyon izolasyonu sağlanmaktadır.
- Mevcut giriş ve görev modülleri bozulmamıştır.
- Alt navigasyon korunmuştur.
- Backend ve Flutter testleri başarıyla tamamlanmıştır.
- PDD dokümantasyonu güncellenmiştir.
- Gereksiz backend süreçleri açık bırakılmamıştır.
- CRM web uygulamasına müdahale edilmemiştir.

## 37. Nihai geliştirme raporu

Geliştirme tamamlandığında aşağıdaki başlıklarla Türkçe bir sonuç raporu sun:

1. Tamamlanan işlevler.
2. Oluşturulan dosyalar.
3. Güncellenen dosyalar.
4. Backend API endpointleri.
5. Veritabanı değişiklikleri.
6. Flyway migration durumu.
7. Uygulanan iş kuralları.
8. Yetkilendirme ve organizasyon izolasyonu.
9. Backend test sonuçları.
10. Flutter test sonuçları.
11. Flutter analyze sonucu.
12. Stitch görselinden farklı uygulanan tasarım kararları ve gerekçeleri.
13. Güncellenen PDD dokümantasyonu.
14. Bilinen sınırlılıklar.
15. Sonraki aşamaya bırakılan işlemler.
16. Açık kalan süreçlerin kontrol sonucu.
17. Manuel test için izlemem gereken adımlar.
18. PDD-011 tamamlanma durumu.

Gerçekleştirilmemiş işlemleri tamamlanmış olarak raporlama.

Çalıştırılmamış testleri başarılı olarak raporlama.

Önemli iş kuralları belirsizse bana sor.

Git commit veya git push işlemi gerçekleştirme.

GitHub işlemlerini geliştirme ve manuel doğrulama tamamlandıktan sonra ben gerçekleştireceğim.

Şimdi mevcut projeyi ve tarafımdan verilen tasarım görselini inceleyerek PDD-011 geliştirmesine başla.