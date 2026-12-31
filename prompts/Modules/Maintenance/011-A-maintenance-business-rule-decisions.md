Aşağıdaki iş kurallarını onaylıyorum. PDD-011 geliştirmesine bu kararlar doğrultusunda devam et.

## 1. Kontrol listesi seçimi

Göreve bağlı kontrol listesi bulunmuyorsa Bakım İşlemi ekranı açılabilsin. Ancak kullanıcıya aşağıdaki uyarı gösterilsin:



“Bu bakım görevine henüz kontrol listesi atanmamıştır.”

- Taslak kaydetme işlemi yapılabilsin.
- İşlem Özetine Geç butonu devre dışı olsun.
- Teknisyen kendi kontrol listesi şablonunu oluşturamasın.
- Rastgele veya varsayılan bir kontrol listesi otomatik olarak atanmasın.
- Kontrol listesi atama yetkisi şirket yöneticisine ait olsun.

İleride kontrol listesi şablonları asansör türü, bakım türü ve şirketin teknik bakım prosedürlerine göre yönetilebilsin.



Şimdilik manuel şablon atama yaklaşımını esas al.



Yerel geliştirme ve test ortamında bakım ekranını doğrulayabilmem için uygun bir örnek kontrol listesiyle ilişkilendirilmiş test görevi bulunmasını sağla. Üretim ortamına otomatik örnek veri ekleme.

## 2. Uygulanamaz seçeneği

Uygulanamaz sonucu yalnızca açıkça izin verilen kontrol maddelerinde seçilebilsin.



Mevcut şemada madde bazında izin alanı bulunmadığından uygun bir Flyway migration ile boolean türünde bir izin alanı eklenmesini onaylıyorum.

- Varsayılan değer false olsun.
- İzin verilmeyen maddelerde Uygulanamaz seçeneği kullanılamasın.
- İzin verilen zorunlu maddelerde gerekçe girilmesi zorunlu olsun.
- Backend tarafında da bu kurallar doğrulansın.
- Geçerli şekilde Uygulanamaz olarak değerlendirilen maddeler ilerleme hesabına dahil edilsin.
- Teknisyen kontrol maddesinin uygulanamaz izin ayarını değiştiremesin.

## 3. Genel bakım değerlendirmesi

Aşağıdaki kuralları uygula:

### Kritik uygunsuzluk tamamen giderilmişse

Giderildiğine ilişkin açıklama kaydedilmiş ve gerekli yeniden kontroller gerçekleştirilmişse, başka engelleyici uygunsuzluk bulunmadığı durumda teknisyen Uygun değerlendirmesini seçebilsin.



Kritik uygunsuzluğun geçmiş kaydı silinmesin.

### Kritik uygunsuzluk giderilmemişse

Yalnızca Kullanıma uygun değil değerlendirmesine izin verilsin.



Geçici müdahale yapılması kritik uygunsuzluğun tamamen giderildiği anlamına gelmesin.

### Kritik olmayan ancak giderilmemiş uygunsuzluk varsa

Uygun değerlendirmesine izin verilmesin.



Uygunsuzluk güvenli kullanımı engellemiyorsa Ek müdahale gerekli değerlendirmesi seçilebilsin.



Uygunsuzluk güvenli kullanımı engelliyorsa, seviyesinden bağımsız olarak Kullanıma uygun değil değerlendirmesi seçilmelidir.

### Genel kurallar

- Birden fazla uygunsuzluk varsa en kısıtlayıcı güvenlik durumu esas alınsın.
- Genel değerlendirme otomatik olarak seçilmesin.
- Backend ve frontend doğrulamaları tutarlı olsun.
- Güvenli kullanımı engelleyen durumların belirlenmesinde mevcut teknik iş kuralları esas alınsın. Belirsiz durumlarda sistem otomatik güvenlik onayı üretmesin.
- Teknisyenin değerlendirmesi resmi muayene veya yasal uygunluk belgesi olarak kabul edilmesin.
- Kritik uygunsuzluk giderilmemiş olsa bile teknisyen bakım raporunu gerekli açıklamalarla sonraki raporlama ve yönetici onayı aşamasına hazırlayabilsin.

## 4. Bağımsız bakım formu

Bakım formundaki crm_bakim_id alanının nullable yapılmasını onaylıyorum.



Mobil uygulama şu anda bağımsız olarak geliştirildiğinden CRM bakım kimliği bulunmayan yerel bakım kayıtları oluşturulabilmelidir.

- Yeni bir Flyway migration oluştur.
- Mevcut migration dosyalarını değiştirme.
- Mevcut kayıtları silme.
- Sahte CRM bakım kimliği üretme.
- Yerel bakım kayıtlarını kendi birincil anahtarlarıyla yönet.
- Mevcut foreign key, UNIQUE ve diğer veri bütünlüğü kurallarını incele ve koru.
- İleride gerçekleştirilecek CRM entegrasyonuna uygun yapıyı koru.
- CRM web uygulamasına veya CRM veritabanına müdahale etme.

## 5. PDD kayıtları

Bu dört iş kuralı için verilen kullanıcı onaylarını PDD-011 kapsamındaki iş kuralları ve teknik kararlar dokümanlarına eksiksiz kaydet.



Bu karar metnini ayrıca:



`prompts/Modules/Maintenance/011-A-maintenance-business-rule-decisions.md`



dosyasında arşivle ve prompt indeksini güncelle.



Orijinal PDD-011 promptunu değiştirme.



Veritabanı değişikliklerinden sonra ERD, veri sözlüğü, migration dokümantasyonu ve gereksinim izlenebilirlik matrisini güncelle.



Onaylanan kurallara göre geliştirmeye devam et.



Mevcut test ve süreç yönetimi kurallarını koru. Emülatörde otomatik giriş veya kullanıcı etkileşimi gerçekleştirme. Kendi başlattığın geçici backend süreçlerini işlem sonunda kapat.



Git commit veya push işlemi gerçekleştirme.
