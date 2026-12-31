# PDD-017-R01 – Görevi Bitir İşleminin Görünür Hale Getirilmesi ve Görev Gönderim Akışının Düzeltilmesi

## 1. Prompt arşivleme

Bu promptu herhangi bir kod değişikliğine başlamadan önce eksiksiz ve değiştirmeden aşağıdaki dosyada arşivle:

`prompts/Modules/TaskCompletion/017-R01-task-completion-action-revision.md`

Prompt indeksini güncelle ve SHA-256 eşleşmesini doğrula.

PDD-017 ve PDD-017-A belgelerini değiştirme.

## 2. Kullanıcı tarafından tespit edilen problem

PDD-017 geliştirmesi sonrasında görev ekranında Ara Ver işlemi bulunmaktadır.

Ancak kullanıcı görevi tamamen bitirmek ve yöneticiye göndermek için açık, anlaşılır ve doğrudan erişilebilir bir işlem görememektedir.

Ara Ver işlemi görevi bitirme işleminin yerine geçmemelidir.

Mevcut Görevi Bitir ve Onaya Gönder işleminin hangi ekran ve koşullar altında gösterildiğini incele.

Mevcut çalışan backend altyapısını gereksiz yere yeniden geliştirme.

## 3. Görev işlem düğmeleri

Aktif görevlerde aşağıdaki iki işlem birbirinden ayrı ve açıkça erişilebilir olmalıdır:

- Ara Ver
- Görevi Bitir

Görev duraklatılmışsa Ara Ver yerine Göreve Devam Et gösterilmelidir.

Duraklatılmış görevde de mevcut iş kuralları izin verdiği sürece Görevi Bitir işlemine erişilebilmelidir.

Görevi Bitir işlemi yalnızca gizli veya dolaylı bir ekran geçişinin arkasında bulunmamalıdır.

Mevcut ekran tasarımını ve kurumsal temayı koru.

## 4. Ara Ver işlemi

Ara Ver düğmesine basıldığında:

- Aktif sayaç durmalıdır.
- Birikmiş çalışma süresi korunmalıdır.
- Görev tamamlanmamalıdır.
- Yönetici onay kaydı oluşturulmamalıdır.
- Personel daha sonra göreve devam edebilmelidir.

## 5. Görevi Bitir işlemi

Görevi Bitir düğmesine basıldığında:

1. Mevcut bakım, arıza veya servis formu doğrulanmalıdır.
2. Kaydedilmemiş değişiklikler kontrol edilmelidir.
3. Eksik zorunlu alanlar varsa kullanıcıya gösterilmelidir.
4. Gerekli kontroller başarılıysa kullanıcıdan son gönderim onayı alınmalıdır.

Onay penceresinde aşağıdaki metin kullanılabilir:

**Görevi Bitir ve Onaya Gönder**

Görevinizi bitirmek ve yönetici onayına göndermek istediğinizden emin misiniz? Gönderim tamamlandığında çalışma süreniz durdurulacak ve görev yönetici incelemesine alınacaktır.

Düğmeler:

- Vazgeç
- Onaya Gönder

Kullanıcı Onaya Gönder işlemini onayladığında mevcut PDD-017 submit endpointi kullanılmalıdır.

Başarılı backend yanıtı alınmadan görev tamamlanmış veya gönderilmiş olarak gösterilmemelidir.

## 6. Gönderim sonrası ekran

Başarılı gönderimden sonra:

- Sayaç kalıcı olarak durmalıdır.
- Toplam aktif çalışma süresi gösterilmelidir.
- Görev Yönetici Onayı Bekleniyor durumuna geçmelidir.
- Görev düzenleme işlemleri kapatılmalıdır.
- Ara Ver, Göreve Devam Et ve Görevi Bitir düğmeleri kaldırılmalıdır.
- Görev listesi ve dashboard güncellenmelidir.
- Kullanıcıya görevin başarıyla onaya gönderildiği bildirilmelidir.

Uygulama yeniden açıldığında aynı durum korunmalıdır.

## 7. Gelecekteki web CRM entegrasyonu

Nihai sistemde saha personelinin mobil uygulamadan gönderdiği görev, web CRM uygulamasındaki şirket yöneticisine ulaşacaktır.

Web yöneticisi:

- Görevin saha personeli tarafından bitirildiğini görebilecek.
- Bakım veya arıza raporunu inceleyebilecek.
- Fotoğraf ve belgeleri görüntüleyebilecek.
- Kullanılan malzeme ve parçaları inceleyebilecek.
- Toplam çalışma süresini görebilecek.
- Görevi onaylayabilecek veya revizyon isteyebilecektir.

Ancak mevcut geliştirme aşamasında CRM entegrasyonu kesinlikle yapılmayacaktır.

Mobil backend içerisindeki kalıcı görev durumu, değişmez gönderim içeriği, onay kaydı ve mevcut bildirim altyapısı korunmalıdır.

Bu kayıtlar gelecekte web CRM entegrasyonunda kullanılabilecek şekilde belgelenmelidir.

Gerçek web aktarımı yapılmadığı halde kullanıcıya web sistemine gönderildiğini söyleme.

## 8. V8 migration işlemi

PDD-017 raporuna göre V8 yalnızca izole test veritabanına uygulanmıştır.

Mevcut `elevora_mobile_db` veritabanının Flyway durumunu kontrol et.

Daha önce onaylanan V8 migration dosyasının bütünlüğünü doğrula.

İzole veritabanındaki doğrulama başarılıysa V8 migration işlemini mevcut yerel mobil geliştirme veritabanına uygula.

- Önce mevcut verilerin korunmasını sağlayacak gerekli güvenli önlemleri al.
- Önceki migration dosyalarını değiştirme.
- Veritabanını sıfırlama.
- Mevcut görevleri silme.
- CRM veritabanına müdahale etme.
- PostgreSQL servisini otomatik yeniden başlatma.

Migration sonrasında yeni alanların ve mevcut kayıtların durumunu doğrula.

Başarısızlık halinde işlemi durdur ve hatayı açıkça raporla.

## 9. Test senaryoları

Aşağıdaki senaryoları doğrula:

1. Aktif görevde Ara Ver ve Görevi Bitir işlemlerinin ayrı gösterilmesi.
2. Ara Ver işleminin onay kaydı oluşturmaması.
3. Görevi Bitir işleminin erişilebilir olması.
4. Eksik form bilgilerinde gönderimin engellenmesi.
5. Gönderim onay penceresinin çalışması.
6. Gönderimden vazgeçildiğinde mevcut durumun korunması.
7. Başarılı gönderimde sayacın durması.
8. Başarılı gönderimde yönetici onay kaydının oluşması.
9. Başarısız gönderimde hatalı başarı mesajı gösterilmemesi.
10. Mükerrer gönderimin engellenmesi.
11. Gönderilen görevin düzenlenememesi.
12. Uygulama yeniden açıldığında görev durumunun korunması.
13. Diğer aktif görevlerin etkilenmemesi.
14. Bakım, arıza ve servis görevlerinin tamamında akışın çalışması.
15. V8 migration sonrasında mevcut verilerin korunması.
16. Önceki modüllerin regresyon testleri.

Maven verify, Flutter test ve Flutter analyze çalıştır.

## 10. Çalışma sınırları

- CRM entegrasyonu yapma.
- Yeni ve kapsamlı Stitch ekranları tasarlama.
- Mevcut yetkilendirme kurallarını değiştirme.
- Yöneticiye kendi görevini onaylama yetkisi verme.
- Android emülatörünü otomatik başlatma.
- Otomatik cihaz etkileşimi gerçekleştirme.
- Git commit veya push yapma.
- Kullanıcının çalışan süreçlerini kapatma.

Testler için başlatılan geçici süreçleri kapat ve 8082 portunun durumunu raporla.

## 11. Sonuç raporu

Aşağıdaki bilgileri sun:

- Görevi Bitir düğmesinin daha önce neden görünmediği.
- Yapılan frontend değişiklikleri.
- Kullanılan backend endpointleri.
- Sayaç durdurma doğrulaması.
- Yönetici onay kaydı doğrulaması.
- Yerel V8 migration sonucu.
- Mevcut verilerin korunma durumu.
- Backend ve Flutter test sonuçları.
- Flutter analyze sonucu.
- PDD arşivleme ve SHA-256 sonucu.
- Manuel kabul adımları.
- Kalan eksiklikler.
- Süreç ve port kontrolü.

Yalnızca analiz ve prompt arşivleme yaparak durma. Onaylanan kapsam içerisindeki geliştirmeleri tamamla.