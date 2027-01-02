# ELEVORA Mobile

[PDD-038.04.2 — İzole prova](docs/038-04-2-rehearsal.md) · Mobil V14 şeması eşleşti. Kalıcı işlemler onay bekliyor.

[PDD-038.04.1 — Yetki ve Flyway planı](docs/038-04-1-grants.md) · Onay bekliyor. CRM portföy tablosu eksik. Mobil baseline uygulanmadı.

[PDD-038.04.1 — Yetki ve Flyway planı](docs/038-04-1-grants.md) · Onay bekliyor. CRM portföy tablosu eksik. Mobil baseline uygulanmadı.

[PDD-038.03–04 Neon demo kurulumu](docs/038-03-04-demo.md) · İki şema kuruldu. Uygulama rolleri demo tablolarında salt okunur.

[PDD-038.03–04 Neon demo kurulumu](docs/038-03-04-demo.md) · İki şema kuruldu. Uygulama rolleri demo tablolarında salt okunur.

[PDD-038.02 — Render + Neon](docs/038-02-render-neon.md) · PARTIAL · Mobil ve CRM için ayrı production profilleri ve Render şablonları hazır. Gerçek veriler için kalıcı dosya alanı ve geçiş onayı gerekiyor. Yerel çalıştırmada production profilini kullanmayın.

[PDD-038.02 — Render + Neon](docs/038-02-render-neon.md) · PARTIAL · Mobil ve CRM için ayrı production profilleri ve Render şablonları hazır. Gerçek veriler için kalıcı dosya alanı ve geçiş onayı gerekiyor. Yerel çalıştırmada production profilini kullanmayın.

## [PDD-037.06](prompts/Modules/TechnicianPerformance/037-06-performance-usability.md) — Performans ekranı ve hesap değişimi

## [PDD-037.05](prompts/Modules/TechnicianPerformance/037-05-performance-audit.md) — Performans hesapları ve izolasyon incelemesi

## [PDD-037.04](prompts/Modules/TechnicianPerformance/037-04-performance-charts.md) — Performans grafikleri

## [PDD-037.03](prompts/Modules/TechnicianPerformance/037-03-performance-screen.md) — Performansım ekranı

## [PDD-037.02](prompts/Modules/TechnicianPerformance/base.md) — Kişisel performans API’si

## [PDD-037.01](docs/modules/037-01-technician-performance.md) — Teknisyen performans altyapı analizi

## [PDD-036.08](docs/modules/036-08-crm-v37.md) — Ana CRM V37 uygulandı · Kamera BLOCKED

## [PDD-036.07](docs/modules/036-07-qr-validation.md) — QR toplu doğrulama · PARTIAL

## [PDD-036.06](docs/modules/036-06-qr-security.md) — QR güvenliği ve hata yönetimi · PARTIAL

## [PDD-036.05](docs/modules/036-05-elevator-identity.md) — QR sonrası asansör dijital kimliği · PARTIAL

## [PDD-036.04](docs/modules/036-04-mobile-qr.md) — QR Tara · PARTIAL

Saha personeli ana sayfa ve Müşteriler ekranından asansör etiketini tarayabilir. CRM V37 ve mobil servis bağlantısı gerekir.

## [PDD-035](prompts/Modules/Notifications/035-notification-preferences.md) — Bildirim tercihleri · PARTIAL

Atama ve plan değişiklikleri ortak tercihi kullanır. Bakım hatırlatması plan gününden bir gün önce ilk ana ekran veya Bildirim Merkezi yenilemesinde oluşur. Acil arıza ve düzeltme talepleri zorunludur. Ses ve titreşim cihazda hesap bazında saklanır. Test ve derleme yapılmadı.

## [PDD-033.09.9](prompts/Deployment/033-09-9-release-checklist.md) — Yayın BLOCKED

Önceki raporlarda Flutter ve backend testleri **PASS**, manuel senaryolar ve gerçek CRM aktarımı **PARTIAL**. Cihaz ortamı **BLOCKED**.

- [ ] **HTTPS** — Onaylı üretim API adresini `MOBILE_PROD_API_BASE_URL` ile tanımlayın ve TLS bağlantısını doğrulayın.
- [ ] **İmzalı AAB** — Yerel imza denemesi geçti. Yükleme sertifikasını Play App Signing kaydıyla eşleştirin, imzalı AAB üretin ve sürüm kodu, izinler, hedef API ve 16 KB uyumluluğunu kontrol edin.
- [ ] **Gizlilik** — Kurum, saklama, silme ve aktarım bilgilerini kesinleştirin. KVKK, gizlilik ve kullanım metinlerini onaylatın. Politikayı girişsiz HTTPS sayfasında yayımlayıp uygulama ve Console ile eşleştirin.
- [ ] **Data Safety** — [Veri envanterini](docs/033-07-privacy.md) sürümler ve SDK’larla karşılaştırın. Toplama, paylaşım, şifreleme ve hesap silme beyanlarını doğrulayıp formu tamamlayın.
- [ ] **İletişim** — KVKK başvuru adresini, gizlilik kanalını, destek e-postasını ve yönetici iletişim bilgilerini doğrulayın. Pasif iletişim seçeneklerini yapılandırın.
- [ ] **Manuel cihaz** — ADB bağlantısını kurun. Aşağıdaki yedi senaryoyu izole ortamda uygulayıp sonuçları kaydedin. Üretim hata görünümünü de kontrol edin.

[Play Console kontrol listesinde](docs/033-09-6-7-publication.md) kalan yayıncı doğrulamasını, mağaza görsellerini, beyanları, inceleme ve üretim erişimini tamamlayın. Gerçek CRM aktarımı için ayrı doğrulama bekleniyor.

[PDD-033.09.8](prompts/Testing/033-09-8-manual-validation.md) **Manuel doğrulama ortamı BLOCKED** — 31.12.2026

ADB cihaz listelemedi. 8082 boştu. Testler çalıştırılmadı. USB hata ayıklamasını açıp bilgisayarı yetkilendirin. `adb devices -l` çıktısında cihazın durumu `device` olmalı. Yalnızca CRM ve ana DB’den ayrılmış, cihazdan erişilebilir test API’siyle çalışın. İki ayrı test hesabı ve tamamlanabilir bir test görevi hazırlayın.

- [ ] Uygulamayı zorla durdurup açın ve oturum durumunu kontrol edin.
- [ ] A hesabıyla giriş yapıp görevlerini kontrol edin.
- [ ] Çıkış yapın ve geri tuşuyla özel ekranların açılmadığını doğrulayın.
- [ ] B hesabına geçin ve A’nın verilerinin görünmediğini doğrulayın.
- [ ] B’nin test görevini tamamlayıp listeyi yenileyin.
- [ ] Test raporunu gönderip durumunu kontrol edin.
- [ ] Bağlantıyı kesip yeniden kurun. Hata bildirimini, veri kaybı ve çift kayıt olup olmadığını kontrol edin.

[PDD-033.09.6–7](prompts/Deployment/033-09-6-7-publication.md) **Yayın BLOCKED** — 30.12.2026

[Türkçe mağaza açıklaması ve yayın kontrol listesi](docs/033-09-6-7-publication.md) hazır. Kurum ve iletişim bilgileri, KVKK ve gizlilik metinleri, herkese açık politika URL’si, Data Safety beyanı, üretim HTTPS adresi, imzalı AAB ve Play Console doğrulamaları açık. Manuel cihaz kontrolleri ve gerçek CRM aktarımı PARTIAL durumunda.

[PDD-033.09.4–5](prompts/Deployment/033-09-4-5-release.md) **BLOCKED** — 30.12.2026

Onaylı HTTPS adresi yok. Gradle release ön kontrolü artık eksik veya geçersiz üretim adresini de reddediyor. Debug ön kontrolü geçti. Yeni yerel yükleme anahtarıyla imza denemesi geçti. Gradle anahtarı algıladı ve eksik adres nedeniyle durdu. AAB üretilmedi. Play kaydı doğrulanmadı. Önceki PARTIAL/BLOCKED kayıtları korunuyor.

Onaylı adres `MOBILE_PROD_API_BASE_URL` ortam değişkeninde hazır olduğunda aynı Windows hesabında, yeni bir PowerShell oturumunda `frontend` dizininden çalıştırın. DPAPI parolası bu hesaba bağlıdır. Anahtarı ve parolayı güvenli şekilde ayrıca yedekleyin. Yalnızca açık sertifika `upload.pem` paylaşılabilir.

```powershell
try {
    $dir = Join-Path $env:USERPROFILE '.elevora\upload'
    $env:ELEVORA_UPLOAD_STORE_FILE = Join-Path $dir 'upload.p12'
    $env:ELEVORA_UPLOAD_KEY_ALIAS = 'elevora-upload'
    $secret = Get-Content -LiteralPath "$dir\password.dpapi" | ConvertTo-SecureString
    $env:ELEVORA_UPLOAD_STORE_PASSWORD = [Net.NetworkCredential]::new('', $secret).Password
    $env:ELEVORA_UPLOAD_KEY_PASSWORD = $env:ELEVORA_UPLOAD_STORE_PASSWORD
    flutter build appbundle --release --dart-define=MOBILE_PROD_API_BASE_URL=$env:MOBILE_PROD_API_BASE_URL
} finally {
    $env:ELEVORA_UPLOAD_STORE_PASSWORD = $null
    $env:ELEVORA_UPLOAD_KEY_PASSWORD = $null
    $env:ELEVORA_UPLOAD_STORE_FILE = $null
    $env:ELEVORA_UPLOAD_KEY_ALIAS = $null
    if ($secret) { $secret.Dispose() }
}
```

[PDD-033.09.3](prompts/Testing/033-09-3-emulator-validation.md) **PARTIAL** — 30.12.2026

ADB bağlı cihaz listelemedi. AGENTS.md 29–36 uyarınca yedi senaryo geliştiricinin manuel doğrulamasını bekliyor (0/7 çalıştırıldı). Gerçek CRM aktarımı doğrulanmadı. Önceki **BLOCKED** maddeleri açık.

| İzole test ortamında manuel kontrol | Beklenen sonuç |
|---|---|
| Oturum açıkken uygulamayı tamamen kapatıp aç | Giriş ekranı açılır, önceki hesap bilgileri görünmez. |
| A hesabıyla giriş yap | Yalnızca yetkili ekranlar ve görevler açılır. |
| Çıkış yap ve geri dön | Korumalı ekranlara erişilemez. |
| B hesabına geç | A hesabının görev, taslak, fotoğraf ve bildirimleri görünmez. |
| Atanmış test görevini tamamla | Zorunlu alanlar denetlenir, görev durumu doğru güncellenir. |
| Test raporunu yönetici onayına gönder | Rapor onay geçmişinde bir kez görünür. CRM aktarımı ayrıca doğrulanmalıdır. |
| Bağlantıyı kes, çevrimdışı çıkış yap ve yeniden bağlan | Yerel erişim hemen kapanır, bağlantı dönünce eski oturum sunucuda iptal edilir. |

[PDD-033.09.2](prompts/Testing/033-09-2-backend-tests.md) **PASS** — 30.12.2026

İzole PostgreSQL 17 kümesinde iki geçici veritabanıyla 67/67 backend testi geçti, atlanan yok. Önceki 37 atlama, parametreli senaryolar çalışınca 48 entegrasyon testine açıldı. Token rotasyonu, eşzamanlı yenileme, oturuma özel çıkış, hesap ve organizasyon izolasyonu ile yetki kontrolleri geçti. PDD-019-A uyarınca değişen imzalı raporun imzasız reddi ve yeni imzayla kabulü test edildi. Üretim kodu değişmedi. Önceki **BLOCKED** maddeleri ve manuel kontroller açık.

[PDD-033.09.1](prompts/Testing/033-09-1-session-tests.md) **PASS** — 30.12.2026

Altı test eski e-posta hatırlama davranışını, üç test soğuk başlangıçta oturumun geri yüklenmesini bekliyordu. Testler giriş öncesi veri temizliğini ve açıkça giriş yaptıktan sonra arka plandan dönüşü doğruluyor. İsteğe bağlı logout tokenının JSON çıktısı korunarak analiz bildirimi giderildi. Flutter analizi temiz, 121/121 test geçti. PDD-033.09 kapsamındaki cihaz kontrolleri hâlâ manuel doğrulama bekliyor.

[PDD-033.09](prompts/Testing/033-09-validation.md) **PARTIAL** — 30.12.2026

- **PASS** Yinelenen yedekleme öznitelikleri kaldırıldı. Debug APK üretildi. Birleşik debug manifestinde yedekleme kapalı. Hedef SDK 36 [Google Play hedef API koşulunu](https://support.google.com/googleplay/android-developer/answer/11926878) karşılıyor.
- **FAIL** Flutter analizinde `auth_models.dart:169` için tek bilgi bildirimi (use_null_aware_elements). Flutter testlerinde 112 geçti, 9 başarısız. Eski e-posta hatırlama, otomatik oturum açma ve arka plandan dönüş beklentileri PDD-033.01–02 ile birlikte incelenmeli. Görev ve taslak izolasyonu testleri geçti.
- **PARTIAL** Mobil backend testlerinde 19 geçti. Ayrı test DB ayarları bulunmadığı için 37 test atlandı. Cihazda soğuk başlangıç, oturum dönüşü, çevrimdışı çıkış ve yeniden bağlantı, hesap değişimi, izinler ve görev tamamlama manuel doğrulama bekliyor.
- **BLOCKED** Üretim API adresi, [yükleme anahtarı](https://developer.android.com/studio/publish/app-signing), [gizlilik ve Data Safety](https://support.google.com/googleplay/android-developer/answer/10144311) bilgileri ve destek kanalları doğrulanmadı. Release/AAB üretilmedi.

[PDD-033.08](prompts/Deployment/033-08-production-errors.md) • Flutter üretim hatalarında ayrıntılar gizlenir. HTTP 408 zaman aşımı olarak gösterilir. **BLOCKED** — “Sorun Bildir” için doğrulanmış destek kanalı ve “Yöneticimle İletişime Geç” için yönetici iletişim bilgisi bulunmadığından iki seçenek pasif. Üretim hata görünümü ve bağlantı kesintisi manuel doğrulama bekliyor.

[PDD-033.07](prompts/Security/033-07-privacy.md) • [Veri envanteri, Google Play Data Safety ve hesap silme değerlendirmesi](docs/033-07-privacy.md). KVKK, gizlilik ve kullanım koşulları taslakları giriş ekranından ve ayarlardan okunabilir. **BLOCKED** — kurum, iletişim, saklama, aktarım ve yayın bilgileri doğrulanmalıdır.

[PDD-033.06](prompts/Security/033-06-android-permissions.md) kapsamında Android uygulama yedekleri kapatıldı. [Android yedekleme kuralları](https://developer.android.com/identity/data/autobackup) ile uygulama verileri bulut yedeğinden ve cihazlar arası aktarımdan dışlandı. Kamera ve dosya seçimi kullanıcı işlemiyle başlar. Kullanıcının dışa aktardığı belgeler bu korumanın dışındadır.

[PDD-033.05](prompts/Deployment/033-05-release-signing.md) **BLOCKED** — Google Play yükleme anahtarı yapılandırılmadı. Keystore dosyasını depo dışında tutun. Korumalı CI ortamında `ELEVORA_UPLOAD_STORE_FILE` için mutlak yolu, `ELEVORA_UPLOAD_STORE_PASSWORD`, `ELEVORA_UPLOAD_KEY_ALIAS` ve `ELEVORA_UPLOAD_KEY_PASSWORD` için gizli değerleri sağlayın.

Paket `com.elevora.elevora_mobile`, hedef SDK yerel Flutter ile 36, sürüm `1.0.0+1`. Her yeni Play yüklemesinde versionCode değerini artırın. Üretim adresi ve imzalama hazır olduğunda `frontend` dizininde PowerShell ile `flutter build appbundle --release --dart-define=MOBILE_PROD_API_BASE_URL=$env:MOBILE_PROD_API_BASE_URL` kullanın. Çıktı `build/app/outputs/bundle/release/app-release.aab` dosyasıdır.

[PDD-033.04](prompts/Deployment/033-04-api-config.md) **BLOCKED** — Üretim adresi henüz doğrulanmadı. Release için onaylı HTTPS kök adresini korumalı CI ayarından `--dart-define=MOBILE_PROD_API_BASE_URL=...` ile aktarın. Adres yoksa istek gönderilmez. IP, localhost, ngrok ve bilinen test ortamı etiketleri reddedilir. Alan adı kontrolü tek başına ortamı doğrulamaz. Derlemeye gömülen adrese gizli bilgi eklemeyin.

[PDD-033.03](prompts/Security/033-03-offline-logout-backend.md) kapsamında mobil backend rotasyondan hemen önce oturum süresini tekrar kontrol eder. Aynı çıkış isteğinin tekrarı ilk iptal nedenini değiştirmez.

[PDD-033.01](prompts/Security/033-01-session-policy.md) kapsamında soğuk başlangıçta boş giriş formu gösterilir. Arka plandan dönüşte geçerli oturum doğrulanarak korunur.

[PDD-033.02](prompts/Security/033-02-logout-account-isolation.md) kapsamında mobil backend giriş ve yenileme yanıtlarında yalnızca ilgili oturumun çıkışında geçerli bir `logoutToken` verir. Önce mobil backend güncellenmelidir. Eski oturumlarda bu anahtar yoksa çevrimdışı iptal tekrar denenemez. Yeni oturumlarda bekleyen iptal, uygulama açıldığında, ön plana döndüğünde ve ön planda dakikada bir denenir. Kaydedilmemiş formlar ve yüklemeye alınan ekler şifreli olarak hesap ve görev bazında korunur.

## PDD-020 Görev Onay Durumu ve İşlem Geçmişi

Görevlerim ekranında aramanın üzerindeki **Onay ve İşlem Geçmişi** kartından kişisel gönderimlere, yönetici değerlendirmelerine ve sürümlü raporlara ulaşılır. PDFBox 3.0.5 ile oluşturulan PDF, Android dosya seçicisiyle kaydedilir. V10 şeması korunur.

[Modül](docs/modules/task-approval-history/01-overview.md) · [API](docs/modules/task-approval-history/05-api-contract.md) · [Testler](docs/modules/task-approval-history/08-test-results.md) · [Cihaz kabulü](docs/modules/task-approval-history/09-manual-acceptance.md)

## PDD-019 Müşteri İmzası ve Teslim Onayı

[Modül](docs/modules/customer-signature-delivery/01-overview.md) · [API](docs/modules/customer-signature-delivery/05-api-contract.md) · [Test sonuçları](docs/modules/customer-signature-delivery/08-test-results.md) · [Manuel kabul](docs/modules/customer-signature-delivery/09-manual-acceptance.md)

Yeni gönderimlerde güncel rapora bağlı imza veya gerekçeli imzasız girişim zorunludur. PDD-020 ön incelemesinde yerel V9 ve V10 uygulamaları ve sağlama toplamları doğrulandı.

## PDD-018 İşlem Özeti ve Servis Raporu

[Modül](docs/modules/operation-summary-report/01-overview.md) · [API](docs/modules/operation-summary-report/05-api-contract.md) · [Testler](docs/modules/operation-summary-report/08-test-results.md) · [Manuel kabul](docs/modules/operation-summary-report/09-manual-acceptance.md)

Yeni gönderimler güncel teknik form, rapor ve teslim sürümlerini gerektirir.

## PDD-017 Görev tamamlama ve onay

[İş akışı](docs/modules/task-completion-workflow/01-requirements.md) · [REST API](docs/modules/task-completion-workflow/06-api-contract.md) · [Manuel kabul](docs/modules/task-completion-workflow/09-manual-acceptance.md)

Mobil backend Flyway V8 gerektirir. Aktif görev detayında veya formda [Görevi Bitir](docs/modules/task-completion-workflow/11-action-revision.md) ile doğrulamayı başlatın. Yönetici kararları REST API üzerinden verilir.

ELEVORA Mobile, asansör bakım ve teknik servis süreçlerini mobil cihazlardan yönetmek için geliştirilen bir Android uygulaması ve REST API projesidir. Mevcut ELEVORA CRM ile entegrasyon planlanmaktadır.

- `frontend/` Flutter ve Dart ile geliştirilen Android uygulamasını içerir. Sunum, durum yönetimi ve veri erişimi ayrı katmanlara ayrılır.
- `backend/` Java 17, Spring Boot ve Maven kullanan REST API projesini içerir. PostgreSQL 17 ve Flyway veri altyapısını sağlar.

Geliştirme Prompt Driven Development (PDD) yaklaşımıyla yürütülür. Resmî promptlar özgün metinleriyle arşivlenir ve revizyonlar ayrı dosyalarda tutulur.

Başlangıç projeleri ve katmanlı mimari PDD-001 kapsamında hazırlandı. Proje kapsamı ve gereksinimler PDD-002 kapsamında belgelendi. Mobil veritabanı modeli ve CRM veri eşlemesi PDD-003 kapsamında tasarlandı. PDD-004 kapsamında yerel PostgreSQL şeması Flyway ile kuruldu ve backend bağlantısı doğrulandı.

- [Katmanlı Mimari](docs/architecture/README.md)
- [PDD Prompt Arşivi](prompts/README.md)
- [PDD-001](prompts/Rules/001-layered-architecture.md)
- [PDD-002](prompts/Rules/002-requirements-analysis.md)
- [PDD-003](prompts/Rules/003-database-design.md)
- [PDD-004](prompts/Rules/004-database-implementation.md)
- [PDD-005](prompts/Security/005-authentication-authorization-backend.md)
- [PDD-006](prompts/Security/006-login-frontend.md)
- [PDD-006](prompts/Security/006-login-frontend.md)
- [PDD-005](prompts/Security/005-authentication-authorization-backend.md)
- [Veritabanı tasarımı ve dokümanları](docs/database/01-database-overview.md)
- [Veritabanı kurulumu ve backend başlangıcı](docs/database/11-database-installation.md)
- [Migration doğrulama sonuçları](docs/database/12-migration-validation.md)

## Mobil kimlik doğrulama

PDD-006, Flutter giriş ekranını ve güvenli cihaz oturumu yönetimini sağlar. Android emülatöründe debug API adresi `http://10.0.2.2:8082` olur. Geliştirmede fiziksel cihaz için `--dart-define=MOBILE_API_BASE_URL=https://...` ile Mobile Backend adresi verilir. [Flutter gereksinimleri](docs/modules/authentication/08-login-frontend-requirements.md) · [Mimari](docs/modules/authentication/09-login-frontend-architecture.md) · [Test sonuçları](docs/modules/authentication/10-login-frontend-test-results.md)

PDD-006, Flutter giriş ekranını ve güvenli cihaz oturumu yönetimini sağlar. Android emülatöründe debug API adresi `http://10.0.2.2:8082` olur. Geliştirmede fiziksel cihaz için `--dart-define=MOBILE_API_BASE_URL=https://...` ile Mobile Backend adresi verilir. [Flutter gereksinimleri](docs/modules/authentication/08-login-frontend-requirements.md) · [Mimari](docs/modules/authentication/09-login-frontend-architecture.md)

PDD-005 Spring Security, JWT, tenant ve oturum yönetimini mobil backend'e ekledi. O aşamadaki CRM bağlantı planı tarihsel kayıttır. PDD-007-B ile mobil kullanıcı girişi yerel sağlayıcı üzerinden çalışır.

- [Kimlik doğrulama gereksinimleri](docs/modules/authentication/01-authentication-requirements.md)
- [Mobil API sözleşmesi](docs/modules/authentication/03-api-contract.md)
- [CRM servis sözleşmesi](docs/modules/authentication/05-crm-authentication-contract.md)
- [Güvenlik ve çalışma ortamı ayarları](docs/modules/authentication/06-security-and-session-management.md)
- [Test senaryoları ve sonuçları](docs/modules/authentication/07-test-scenarios-and-results.md)

## Mobil kimlik doğrulama

PDD-005 Spring Security, JWT, tenant ve oturum yönetimini mobil backend'e ekledi. O aşamadaki CRM bağlantı planı tarihsel kayıttır. PDD-007-B ile mobil kullanıcı girişi yerel sağlayıcı üzerinden çalışır.

- [Kimlik doğrulama gereksinimleri](docs/modules/authentication/01-authentication-requirements.md)
- [Mobil API sözleşmesi](docs/modules/authentication/03-api-contract.md)
- [CRM servis sözleşmesi](docs/modules/authentication/05-crm-authentication-contract.md)
- [Güvenlik ve çalışma ortamı ayarları](docs/modules/authentication/06-security-and-session-management.md)
- [Test senaryoları ve sonuçları](docs/modules/authentication/07-test-scenarios-and-results.md)

PDD-007-A kapsamında CRM test organizasyonu ve mevcut yönetici doğrulandı. Saha personeli hesabının oluşturulması bekliyor. [PDD-007-A](prompts/Modules/Personnel/007-A-crm-field-personnel-creation.md) · [CRM test hesapları](docs/modules/authentication/11-crm-test-accounts.md) · [Doğrulama sonuçları](docs/modules/authentication/12-field-personnel-creation-test-results.md)

## Yerel backend çalıştırma

PDD-007-B ile mobil kimlik doğrulama kendi PostgreSQL veritabanında çalışır. CRM entegrasyonu mobil modüller tamamlanana kadar ertelendi. Yerel hesapları bir kez oluşturup Android emülatöründe `frontend` dizininden `flutter run` ile giriş yapabilirsiniz. [Bağımsız geliştirme kararı](docs/architecture/02-independent-development-decision.md) · [Yerel test hesapları](docs/modules/authentication/16-local-test-accounts.md)

`backend/application-local.example.properties` dosyasını `backend/application-local.properties` adıyla kopyalayın. Yerel PostgreSQL parolasını `DB_PASSWORD` alanına girin. `MOBILE_JWT_KEY` için kriptografik rastgele üretilmiş en az 32 baytı standart Base64 biçiminde bir kez kaydedin. PowerShell'de anahtarı yerel olarak üretmek için aşağıdaki komutu kullanabilirsiniz.

```powershell
$key = [byte[]]::new(32)
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
try { $rng.GetBytes($key) } finally { $rng.Dispose() }
[Convert]::ToBase64String($key)
```

Git bu yerel dosyayı dışlar. Spring Boot, backend çalışma dizininden dosyayı otomatik yükler. Yerel PostgreSQL çalışırken `backend` dizininde iki komuttan birini kullanın.

```powershell
mvn spring-boot:run
.\mvnw.cmd spring-boot:run
```

Backend `http://localhost:8082` üzerinde açılır. CRM entegrasyonu hazır olduğunda `MOBILE_CRM_BASE_URL` ve `MOBILE_CRM_SERVICE_TOKEN` yerel dosyada ayarlanabilir. Üretimde `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `MOBILE_JWT_KEY` ve gerekiyorsa CRM değerlerini güvenli ortam değişkenleriyle sağlayın. Ortam değişkenleri aynı adlı yerel değerlerin önüne geçer. [Örnek yapılandırma](backend/application-local.example.properties) · [PDD-005-R02](prompts/Deployment/005-R02-local-development-configuration.md)

## Kapsam ve gereksinim dokümanları

- [Proje kapsamı](docs/01-project-overview.md)
- [Fonksiyonel gereksinimler](docs/02-functional-requirements.md)
- [Fonksiyonel olmayan gereksinimler](docs/03-non-functional-requirements.md)
- [Veri gereksinimleri](docs/04-data-requirements.md)
- [İş kuralları](docs/05-business-rules.md)
- [Kullanıcı rolleri ve izinleri](docs/06-user-roles-and-permissions.md)
- [Gereksinim izlenebilirliği](docs/07-requirements-traceability.md)
- [CRM entegrasyon analizi](docs/08-crm-integration-analysis.md)

## Saha personeli ana sayfası

Saha personeli girişten sonra görev özetini, acil ve günlük görevleri ve yaklaşan bakımları görür. Mobil backend yalnızca oturum sahibinin şirketine ve atamalarına ait verileri döndürür. Görevler, Takvim, Müşteriler ve Ayarlar için ortak navigasyon kabuğu kullanılır. [PDD-008](prompts/Modules/Dashboard/008-dashboard-and-bottom-navigation.md) · [Uygulama ve yerel çalıştırma](docs/modules/dashboard/04-dashboard-implementation.md) · [Test sonuçları](docs/modules/dashboard/05-dashboard-test-results.md)

## Görevlerim

Görevler sekmesi saha personelinin kendi atamalarını mobil backend üzerinden listeler. Arama, durum ve gelişmiş filtreler, öncelik ve planlanan tarih sıralaması ile sayfalama sunar. Ana sayfa özet kartları ilgili filtrelerle listeyi açar. [PDD-009](prompts/Modules/Tasks/009-task-list-and-filtering.md) · [API sözleşmesi](docs/modules/tasks/03-task-list-api-contract.md) · [Manuel doğrulama](docs/modules/tasks/07-task-list-manual-verification-checklist.md)

## Görev Detayı

Saha personeli ana sayfa veya görev listesinden kendi görevini açar. Atanmış görev backend onayıyla başlatılır. Başlangıç zamanı ve işlem geçmişi birlikte kaydedilir. [PDD-010](prompts/Modules/Tasks/010-task-detail-and-task-start.md) · [API sözleşmesi](docs/modules/tasks/10-task-detail-api-contract.md) · [Manuel doğrulama](docs/modules/tasks/14-task-detail-manual-verification-checklist.md)

## Bakım İşlemi

Saha personeli aktif bakım görevinin kontrol listesini doldurur, uygunsuzlukları ve yapılan işlemleri taslak olarak kaydeder. Yerel geliştirmede **PDD-011-TEST** görevi iki örnek kategori içerir. [PDD-011](prompts/Modules/Maintenance/011-maintenance-operation.md) · [Kullanıcı kararları](prompts/Modules/Maintenance/011-A-maintenance-business-rule-decisions.md) · [API sözleşmesi](docs/modules/maintenance/04-maintenance-api-contract.md) · [Manuel doğrulama](docs/modules/maintenance/06-maintenance-test-results.md)

## Arıza ve Servis İşlemi

Saha personeli arıza ve servis kontrolü görevlerinde ilk inceleme, teşhis veya servis değerlendirmesi, müdahale, son kontroller ve takip bilgilerini taslak olarak kaydeder. Yerel doğrulama kodları **PDD-012-TEST** ve **PDD-012-SERVICE-TEST**. [PDD-012 modülü](docs/modules/fault-service/01-fault-service-overview.md) · [Test sonuçları](docs/modules/fault-service/06-fault-service-test-results.md)

## Görev ekleri ve kullanılan malzemeler

Bakım ve arıza/servis formlarından [Fotoğraf ve Belgeler](docs/modules/photo-document-management/01-photo-document-management-overview.md) ve [Malzeme ve Parçalar](docs/modules/material-management/01-material-management-overview.md) açılır. [PDD-015 doğrulama raporu](docs/modules/015-validation.md) test kapsamı ve manuel kabul adımlarını açıklar.

[PDD-016 Türkçe karakter ve arama desteği](docs/modules/turkish-language-support/01-requirements.md) görev, malzeme ve dosya aramalarını kapsar. [Android klavye ve manuel kabul](docs/modules/turkish-language-support/05-manual-acceptance.md) adımlarını cihazda uygulayın.

[PDD-016 Türkçe karakter ve arama desteği](docs/modules/turkish-language-support/01-requirements.md) görev, malzeme ve dosya aramalarını kapsar. [Android klavye ve manuel kabul](docs/modules/turkish-language-support/05-manual-acceptance.md) adımlarını cihazda uygulayın.

Flyway V6 ve V7 gerekir. Backend özel dosya deposu varsayılan olarak kullanıcı ev dizinindeki .elevora-mobile/files altındadır. Üretimde mobile.files.root ile projeden ayrı, yalnız uygulama hesabına açık kalıcı bir dizin seçin. Veritabanı ve içeriği birlikte yedekleyin. Yerel katalog için backend/scripts/pdd014-local-materials.sql yalnız yerel test organizasyonunu hedefler.

[PDD-031.2–031.5 doğrulaması](prompts/Testing/031-02-05-verification-20261225.md) — 25 Aralık 2026 · PARTIAL
