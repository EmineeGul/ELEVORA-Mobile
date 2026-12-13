# Flutter giriş ekranı mimarisi

`main.dart`, uygulama bağımlılıklarını bir araya getirir. `LoginScreen`, form ve dialogları yönetir. `AuthProvider`, yerleşik `ChangeNotifier` ile yüklenme, hata ve doğrulanmış profil bilgisini sunar. `MobileAuthRepository`, saklama ve oturum işlemlerini koordine eder. `AuthApi` dört auth ucunu modellerle eşler ve `ApiClient` JSON, durum kodu, zaman aşımı ve Bearer başlığını yönetir.

| Katman | Dosyalar ve sorumluluk |
| --- | --- |
| Görünüm | `screens/auth/login_screen.dart`, `widgets/labeled_form_field.dart`, `widgets/primary_action_button.dart` |
| Tema | `core/theme/app_theme.dart`, `core/constants/app_colors.dart`, `core/constants/app_spacing.dart` ve Android sistem sans-serif yazı tipi |
| Durum ve gezinme | `providers/auth_provider.dart`, `core/routes/auth_navigation.dart`, `core/constants/mobile_role.dart` |
| İstek ve durum modelleri | `models/auth_models.dart`, `core/errors/auth_failure.dart`, `core/validators/login_validators.dart` |
| Ağ ve güvenli depolama | `services/auth_api.dart`, `repositories/auth_repository.dart`, `core/network/api_client.dart`, `core/config/app_config.dart`, `core/storage/secure_store.dart`, Android `SecureStore.kt` ve `MainActivity.kt` |

`AuthenticatedDestination` başarılı parola girişinden dönen rolü üst navigasyon katmanına iletir. Bir hedef sağlanana kadar giriş ekranı doğrulama durumunu ve çıkış işlemini gösterir. Formdaki parola yalnızca API isteğinde kullanılır. Giriş alanları işletim sistemi otomatik doldurmasına kapalıdır. Hatırlanan e-posta şifreli depodan okunur.

Android Keystore AES-GCM anahtarını tutar. Access ve refresh çifti, kurulum kimliği ve isteğe bağlı e-posta, uygulamanın yedeklenmeyen özel dizininde atomik şifreli kayıtlar olarak saklanır. Güvenli rastgele kurulum kimliği donanım verisi kullanmaz. Soğuk başlangıçta oturum kaydı silinir ve aynı origin’deki eski oturuma `/logout` denenir. Sona ermiş access token için yalnızca iptal amacıyla bir kez refresh denenir. Bu tokenlar tekrar saklanmaz. Çalışan oturumda refresh çağrıları birleştirilir. Başarısız yenileme yerel oturumu kaldırır. [PDD-006-R01 sonuçları](18-login-and-session-behavior-revision.md)

Debug varsayılanı `http://10.0.2.2:8082` adresidir. Android debug ağ politikası HTTP istisnasını bu ana bilgisayarla sınırlar. Fiziksel cihaz veya canlı ortam için `--dart-define=MOBILE_API_BASE_URL=https://...` kullanılır. Normal uygulama yalnızca Mobile Backend ile görüşür. HTTP yönlendirmeleri izlenmez.

`dart:io`, Flutter platform kanalı ve Android Keystore mevcut SDK’larla kullanılır. Ek paket gerekmedi.

[Flutter ağ kılavuzu](https://docs.flutter.dev/data-and-backend/networking) · [Android debug ağ politikası](https://docs.flutter.dev/release/breaking-changes/network-policy-ios-android)
