# Flutter giriş ekranı test sonuçları

Flutter 3.44.5 ve Dart 3.12.2 ile `flutter pub get`, değişen Dart dosyalarında `dart format`, `flutter analyze --no-pub` ve `flutter test --no-pub` çalıştırıldı. Analiz temiz ve 27 test başarılı.

| Tür | Test | Doğrulama |
| --- | --- | --- |
| Unit | 8 | API yolları ve gövde, Bearer ile çıkış, parola metninin korunması ve depolamaya yazılmaması, kurulum kimliği, açılış doğrulaması, tek refresh rotasyonu, başarısız refresh sonrası temizleme, yabancı origin ve desteklenmeyen rol reddi, bağlantı hatası ve zaman aşımı. |
| Widget | 19 | Kurumsal metin ve logo, form alanları, boş ve hatalı giriş, parola görünürlüğü, e-posta hatırlama, iki yardım dialogu, yüklenme ve yinelenen gönderim, rol callback’i, Türkçe hata mesajları, dört viewport ve büyük yazıyla klavye alanı. |

Widget boyutları 320 × 568, 360 × 800, 390 × 844 ve 412 × 915 mantıksal pikseldir. 320 × 568 boyutunda 1,8 yazı ölçeği ve 260 piksel klavye alanı simülasyonunda giriş butonu kaydırılarak erişilebilir kaldı.

## Android emülatörü

Android API 36 x86_64 Pixel_6a emülatöründe debug APK derlendi, kuruldu ve açıldı. 390 × 844 mantıksal piksel ayarında ekran referansla karşılaştırıldı. Üst boşluk sistem alanına göre ayarlandı ve üç kurumsal alt bilgi satırının ilk görünümde okunabildiği doğrulandı. Özgün CRM logo dosyasının SHA-256 özeti mobil asset ile eşleşti.

Emülatörde test girdisiyle gönderilen giriş isteği, yerel Mobile Backend’in `/api/auth/login` ucuna ulaştı ve CRM yapılandırılmadığı için 503 döndü. Uygulama Türkçe hizmet hatasını gösterdi. Başarısız girişten sonra Android’in yedeklenmeyen dizininde yalnızca şifreli kurulum kimliği kaydı vardı. Fiziksel cihazda test yapılmadı.

Gerçek CRM hesabıyla uçtan uca giriş çalıştırılmadı. Entegrasyon senaryoları kontrollü istemci yanıtlarını ve bellekteki test depolamasını kullanır.

## Dosya envanteri

- `frontend/lib/` altında giriş ekranı, iki ortak widget, tema, sabitler, yapılandırma, doğrulayıcılar, modeller, ağ, depolama, auth servis ve repository katmanları, ChangeNotifier ve yönlendirme callback’i.
- `frontend/android/app/src/` altında ana ve debug manifestleri, debug ağ politikası, `MainActivity.kt` ve `SecureStore.kt`.
- `frontend/assets/images/elevora_logo.png` ve asset kaydı için `frontend/pubspec.yaml`.
- `frontend/test/` altında `api_client_test.dart`, `auth_repository_test.dart`, `auth_test_fixtures.dart` ve `login_screen_test.dart`. Önceki sayaç widget testi giriş senaryolarıyla değiştirildi.
- Üç giriş ekranı belgesi, özgün PDD-006 arşivi, ana README, prompt indeksi ve gereksinim izlenebilirliği.

[Frontend mimarisi](09-login-frontend-architecture.md) · [PDD-006 arşivi](../../prompts/006-login-frontend.md)
