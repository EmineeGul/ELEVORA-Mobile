# PDD-006-R01 — Giriş ve oturum başlatma revizyonu

> [PDD-033.01](../../prompts/033-01-session-policy.md) geçerlidir. Aşağıdaki sonuçlar tarihseldir. Soğuk başlangıçta eski oturum açılmaz ve e-posta gösterilmez. Arka plandan dönüşte PDD-028.8 doğrulaması sürer.

## Neden ve düzeltme

`LoginScreen`, başlangıçta `AuthProvider.restore` çağırıyordu. Repository güvenli depodaki access tokenı `/api/auth/me` ile doğruluyor, access token geçersizse refresh tokenı kullanıyordu. Dönen profil, form gönderilmeden rol ekranını açıyordu. İncelenen başlangıç akışında sabit hesapla giriş bulunmadı.

Yeni başlangıçta repository eski oturum kaydını güvenli depodan siler. Aynı backend adresine ait eski tokenla arka planda `/api/auth/logout` çağrılır. Access token reddedilirse eski refresh token yalnızca iptal için bir kez kullanılır. Bu işlem profil üretmez, yeni oturum açmaz ve dönen tokenları güvenli depoya kaydetmez. Uygulama giriş formunu sunmak için uzaktaki iptal sonucunu beklemez.

Rol yönlendirmesi geçerli e-posta ve parola ile başarılı girişten sonra çalışır. Saha personeli ana sayfaya, yönetici mevcut doğrulama ekranına gider. Uygulama çalışırken arka plan geçişleri ve ekran kilidi başlangıç temizliğini tetiklemez. Çalışan oturumun refresh rotasyonu ve eşzamanlı yenileme birleştirmesi korunur. Oturum değiştikten sonra tamamlanan eski yetkili isteklerin sonucu reddedilir.

Beni Hatırla yalnızca e-postayı saklar. Seçim kaldırıldığında saklanan adres silinir. Yeni açılışta parola alanı boştur. Her iki alanda işletim sistemi otomatik doldurması devre dışıdır. Çıkış her iki tokenı yerel olarak siler ve backend iptalini dener. Giriş ekranına dönüldüğünde korumalı ekranlar gezinme yığınından çıkar. Görev ve filtre durumu kapatılan saha personeli rotasıyla birlikte silinir.

Backend erişilemezse önceki sunucu oturumu iptal edilemeyebilir ve kendi geçerlilik süresinin sonuna kadar sunucuda kalabilir. Yerel kimlik bilgileri temizlendiği için uygulama bu oturumu kullanmaz. JWT, backend uçları ve veritabanı şeması korunur.

## Değişen dosyalar

| Dosya | Değişiklik |
| --- | --- |
| `frontend/lib/repositories/auth_repository.dart` | Başlangıç temizliği, eski oturumun iptali, aktif oturum ve eski yanıt kontrolü |
| `frontend/lib/providers/auth_provider.dart`, `frontend/lib/screens/auth/login_screen.dart` | Başlangıç temizliği ve başarılı parola girişinden sonra yönlendirme |
| `frontend/lib/widgets/labeled_form_field.dart` | Giriş alanlarında otomatik doldurmayı kapatma desteği |
| `frontend/lib/screens/auth/session_verification_screen.dart`, `frontend/lib/screens/dashboard/field_personnel_screen.dart` | Çıkış sonrası giriş rotasına dönüş |
| `frontend/test/auth_repository_test.dart`, `frontend/test/login_screen_test.dart`, `frontend/test/dashboard_test.dart` | Başlangıç, yenileme, çevrimdışı çıkış, yaşam döngüsü ve yeniden giriş regresyonları |

## Otomatik doğrulama

Backend testleri geçici `elevora_auth_test` PostgreSQL veritabanında çalıştırıldı. **23 test geçti**, bunların 18'i entegrasyon testi. **37 Flutter birim ve widget testi geçti**. `flutter analyze --no-pub` sorun bildirmedi. Flutter regresyonları soğuk açılış, önceki access ve refresh tokenlar, e-posta hatırlama, boş parola, iki rol, arka plandan dönüş, token rotasyonu, çevrimdışı çıkış ve farklı saha kullanıcısına geçişi kapsar.

Geçici PostgreSQL kümesi durduruldu ve kaldırıldı. Maven ve Java test süreçleri sona erdi. 8082 portunda dinleyici görülmedi.

## Manuel doğrulama

| Önbilgi | İşlem | Beklenen sonuç |
| --- | --- | --- |
| Saha hesabı ve etkin Beni Hatırla | Giriş yap, uygulamayı tamamen kapat ve tekrar aç | Giriş ekranında e-posta dolu, parola boş. Önceki ana sayfa açılmaz. |
| Beni Hatırla kapalı | Giriş yap ve uygulamayı tamamen kapatıp tekrar aç | Giriş ekranında iki alan da boş |
| Oturum açık ve Görevlerim filtresi seçili | Arka plana geç, ekranı kısa süre kilitle ve geri dön | Oturum ve görev filtresi korunur |
| Yönetici veya saha hesabında oturum açık | Backend bağlantısını kapat ve çıkış yap. Cihazın geri düğmesini dene. | Giriş formuna dönülür ve korumalı ekran yeniden açılmaz |
| Önceki saha hesabı çıkış yaptı | Farklı saha hesabıyla giriş yap ve Görevler sekmesine geç | Yeni kullanıcı profili ve kendi görevleri görünür. Önceki görev ve filtreler görünmez. |
| Önceden giriş yapılmış ve backend kapalı | Uygulamayı tamamen kapatıp aç | Giriş ekranı kullanılabilir ve otomatik giriş gerçekleşmez |

Manuel cihaz ve emülatör kabulü bekliyor. [Özgün PDD-006-R01](../../prompts/006-R01-login-and-session-behavior.md)
