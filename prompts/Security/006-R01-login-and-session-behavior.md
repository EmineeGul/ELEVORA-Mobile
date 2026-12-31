# PDD-006-R01 – Giriş Ekranı ve Oturum Başlatma Davranışının Düzeltilmesi

## 1. Tespit edilen problem

ELEVORA Mobile uygulaması tamamen kapatılıp yeniden çalıştırıldığında giriş ekranı gösterilmeden daha önce giriş yapan saha personelinin hesabı otomatik olarak açılmaktadır.

Kullanıcı e-posta ve parola girmeden doğrudan ana sayfaya yönlendirilmektedir.

Bu davranışın değiştirilmesi gerekmektedir.

## 2. Ön inceleme

Geliştirmeye başlamadan önce:

- AGENTS.md dosyasını oku.
- Mevcut kimlik doğrulama PDD belgelerini incele.
- Flutter uygulamasının başlangıç akışını incele.
- AuthProvider veya mevcut oturum yönetimi sınıflarını incele.
- Secure Storage kullanımını incele.
- Access token ve refresh token saklama mekanizmasını incele.
- Beni Hatırla özelliğini incele.
- Otomatik oturum geri yükleme mekanizmasını incele.
- Role bağlı yönlendirme mekanizmasını incele.
- Sabit kullanıcı bilgisi veya geliştirme amaçlı otomatik giriş mekanizması bulunup bulunmadığını kontrol et.

Problemin gerçek nedenini belirlemeden rastgele değişiklik yapma.

## 3. Yeni oturum politikası

Uygulama tamamen kapatılıp yeniden başlatıldığında her zaman giriş ekranı gösterilmelidir.

Daha önce başarılı giriş yapılmış olması otomatik giriş için yeterli olmamalıdır.

Güvenli depolamada önceki oturuma ait token bulunması kullanıcının doğrudan ana sayfaya yönlendirilmesine neden olmamalıdır.

Yeni uygulama başlangıcında önceki oturuma ait yerel kimlik doğrulama bilgilerini güvenli şekilde temizle. Mevcut backend oturum sonlandırma mekanizmasını incele ve önceki oturumun güvenli şekilde sonlandırılmasını mümkün olduğu ölçüde sağla.

Backend erişilemediğinde kullanıcı giriş ekranında kalabilmelidir.

Kullanıcı ancak geçerli e-posta ve parola ile başarılı giriş yaptıktan sonra rolüne uygun ekrana yönlendirilmelidir.

## 4. Beni Hatırla özelliği

Beni Hatırla özelliği yalnızca e-posta adresini hatırlamalıdır.

Beni Hatırla seçiliyse:

- Son başarılı girişte kullanılan e-posta adresi saklanabilir.
- Uygulama yeniden açıldığında e-posta alanı otomatik doldurulabilir.
- Parola alanı her zaman boş olmalıdır.
- Kullanıcı parolasını yeniden girmelidir.
- Otomatik giriş yapılmamalıdır.

Beni Hatırla seçili değilse:

- Daha önce hatırlanan e-posta bilgisi temizlenmelidir.
- Uygulama yeniden açıldığında e-posta alanı boş olmalıdır.
- Parola alanı boş olmalıdır.

Parolayı hiçbir şekilde kalıcı depolamada saklama.

## 5. Uygulama yaşam döngüsü

Uygulamanın tamamen kapatılıp yeniden başlatılması ile arka plana alınması arasındaki farkı koru.

Aşağıdaki durumlarda kullanıcı gereksiz şekilde giriş ekranına yönlendirilmemelidir:

- Uygulamanın kısa süreliğine arka plana alınması.
- Başka bir uygulamaya geçilip geri dönülmesi.
- Ekranın kısa süreliğine kilitlenmesi.
- Uygulama içerisindeki ekran geçişleri.
- Alt navigasyon sekmeleri arasında geçiş yapılması.

Geçerli oturum uygulama çalıştığı sürece korunmalıdır.

Mevcut access token yenileme ve refresh token rotation mekanizmalarını bozma.

## 6. Rol tabanlı yönlendirme

Mevcut kullanıcı rollerini koru:

- COMPANY_ADMIN
- FIELD_PERSONNEL

Başarılı giriş sonrasında kullanıcı kendi rolüne uygun ekrana yönlendirilmelidir.

Saha personelinin ana sayfasını, Görevlerim ekranını ve ortak alt navigasyon altyapısını bozma.

Farklı kullanıcıyla giriş yapıldığında önceki kullanıcının görevleri, profil bilgileri, filtreleri veya önbelleğe alınmış verileri gösterilmemelidir.

## 7. Çıkış işlemi

Mevcut çıkış işlemini kontrol et.

Çıkış yapıldığında:

- Backend oturumu mevcut logout mekanizmasıyla sonlandırılmalıdır.
- Access token temizlenmelidir.
- Refresh token temizlenmelidir.
- Kullanıcıya ait uygulama durumları temizlenmelidir.
- Kullanıcı giriş ekranına yönlendirilmelidir.
- Geri tuşuyla korumalı ekranlara dönülememelidir.

Beni Hatırla seçeneğine uygun olarak yalnızca e-posta bilgisi korunabilir.

Backend bağlantısı bulunmadığında da yerel oturum güvenli şekilde temizlenmelidir.

## 8. Güvenlik ve kapsam

- Sabit kullanıcı bilgileri kullanma.
- Otomatik test hesabı girişi oluşturma.
- Parolaları veya token bilgilerini loglara yazma.
- JWT güvenlik mekanizmasını kaldırma.
- Mevcut veritabanı migration dosyalarını değiştirme.
- Gereksiz veritabanı değişiklikleri gerçekleştirme.
- CRM web projesine müdahale etme.
- CRM entegrasyonu gerçekleştirme.
- Giriş ekranının mevcut görsel tasarımını değiştirme.
- PDD-008 ve PDD-009 geliştirmelerini bozma.

Yalnızca giriş ve oturum davranışıyla ilgili gerekli değişiklikleri gerçekleştir.

## 9. Otomatik testler

Aşağıdaki senaryoları mevcut test altyapısıyla doğrula:

1. İlk uygulama başlangıcında giriş ekranının gösterilmesi.
2. Önceki access token saklanmış olsa bile yeni başlangıçta giriş ekranının gösterilmesi.
3. Önceki refresh token saklanmış olsa bile otomatik giriş yapılmaması.
4. Beni Hatırla seçiliyse e-posta adresinin korunması.
5. Beni Hatırla seçili değilse e-posta adresinin temizlenmesi.
6. Parola alanının yeni başlangıçta boş olması.
7. Geçerli bilgilerle başarılı giriş yapılması.
8. Hatalı parola ile girişin reddedilmesi.
9. Saha personelinin doğru ana sayfaya yönlendirilmesi.
10. Şirket yöneticisinin doğru ekrana yönlendirilmesi.
11. Uygulama arka plana alındığında oturumun korunması.
12. Geçerli oturum sırasında token yenilemenin çalışması.
13. Çıkış işleminde token bilgilerinin temizlenmesi.
14. Farklı kullanıcıyla girişte önceki kullanıcı verilerinin temizlenmesi.
15. Backend kapalıyken uygulamanın giriş ekranını gösterebilmesi.
16. Mevcut ana sayfa ve Görevlerim işlevlerinin bozulmaması.

Mevcut backend ve Flutter testlerini yeniden çalıştır.

Flutter analyze kontrolünü gerçekleştir.

## 10. Emülatör ve süreç yönetimi

AGENTS.md dosyasındaki mevcut kurallara uy.

- Emülatör üzerinde otomatik giriş gerçekleştirme.
- ADB ile e-posta veya parola girme.
- Otomatik tıklama veya kaydırma gerçekleştirme.
- Emülatör gerektiren otomatik entegrasyon testlerini çalıştırma.
- Android emülatörünü kapatma.

Manuel emülatör doğrulamasını geliştirici olarak ben gerçekleştireceğim.

Test için başlattığın geçici Maven, Java ve backend süreçlerini işlem sonunda kapat.

8082 portunun son durumunu kontrol et.

Geliştiricinin başlattığı süreçlere izinsiz müdahale etme.

## 11. PDD dokümantasyonu

Bu promptu eksiksiz ve değiştirmeden aşağıdaki dosyaya kaydet:

`prompts/Security/006-R01-login-and-session-behavior.md`

Mevcut PDD arşivinde bu revizyon numarası kullanılmışsa sıradaki uygun revizyon numarasını kullan ve raporla.

Kimlik doğrulama modülü altında mevcut dokümantasyon standardına uygun bir revizyon sonuç belgesi oluştur.

Belgelerde:

- Problemin gerçek nedeni.
- Önceki oturum davranışı.
- Yeni oturum politikası.
- Yapılan kod değişiklikleri.
- Beni Hatırla davranışı.
- Güvenlik değerlendirmesi.
- Otomatik test sonuçları.
- Manuel doğrulama senaryoları.
- Bilinen sınırlılıklar.

yer almalıdır.

PDD prompt indeksini, ilgili kimlik doğrulama belgelerini ve izlenebilirlik matrisini güncelle.

Önceki PDD promptlarını geriye dönük değiştirme.

Stitch tasarım promptlarını arşivleme.

## 12. Sonuç raporu

İşlem tamamlandığında aşağıdaki bilgileri raporla:

1. Problemin gerçek nedeni.
2. Değiştirilen dosyalar.
3. Yeni giriş davranışı.
4. Beni Hatırla davranışı.
5. Token ve oturum yönetimi.
6. Backend test sonuçları.
7. Flutter test sonuçları.
8. Flutter analyze sonucu.
9. PDD dokümantasyonu.
10. Manuel doğrulama adımları.
11. Geçici süreçlerin temizlenme durumu.
12. 8082 portunun son durumu.
13. Varsa bilinen eksiklikler.

Git add, commit veya push işlemi gerçekleştirme.

Başka modüllerin geliştirilmesine başlama.

Kullanıcı onayını bekle.