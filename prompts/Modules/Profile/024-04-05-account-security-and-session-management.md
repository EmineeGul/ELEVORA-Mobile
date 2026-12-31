# PDD-024.4 ve PDD-024.5 – Hesap Güvenliği ve Oturum Yönetimi

Yalnızca mevcut Profil ve Ayarlar ekranındaki hesap güvenliği ve oturum yönetimi işlevlerini geliştir.

## PDD-024.4 – Hesap Güvenliği ve Şifre Değiştirme

- Kişisel Bilgilerim alanını mevcut gerçek profil verilerine bağla.
- Şifre Değiştir seçeneğinde modal form aç.
- Mevcut şifre, yeni şifre, yeni şifre tekrar ve görünürlük kontrolü ekle.
- Mevcut şifre değiştirme servisi varsa yeniden kullan; yoksa mevcut auth mimarisine uygun endpoint oluştur.
- Mevcut şifreyi backend tarafında doğrula.
- Mevcut parola güvenlik kurallarını uygula.
- Yeni şifreyi mevcut güvenli parola hash mekanizmasıyla sakla.
- Başarılı değişiklikte eski oturumların ve refresh tokenların yeniden kullanılmasını engelle. Mevcut JWT mimarisindeki iptal sınırlılıklarını raporla.
- Kullanıcıyı güvenli şekilde yeniden giriş ekranına yönlendir.
- Parolaları loglama veya yerel depolamaya kaydetme.
- Yükleme, doğrulama, başarı ve hata durumlarını yönet.
- Biyometrik giriş desteklenmiyorsa açıklamayla pasif bırak.

## PDD-024.5 – Oturum Bilgileri ve Güvenli Çıkış

- Mevcut oturum ve cihaz bilgilerini güvenli, salt okunur şekilde göster.
- Yalnızca doğrulanmış kullanıcının kendi oturum bilgilerine erişmesini sağla.
- JWT, refresh token veya hassas oturum verilerini arayüzde gösterme.
- Çıkış Yap butonuna onay penceresi ekle.
- Mevcut kaydedilmemiş veya gönderilmemiş veri tespit mekanizması varsa kullan ve kullanıcıyı uyar.
- Mevcut güvenli logout altyapısını yeniden kullan.
- Çıkışta oturum bilgilerini ve kullanıcıya özel bellek durumunu temizle.
- Kaydedilmiş görevleri, belgeleri, imzaları ve bekleyen yüklemeleri silme.
- Başarılı çıkışta giriş ekranına yönlendir ve geri tuşuyla yetkili ekranlara dönülmesini engelle.

Mevcut tasarımı, kimlik doğrulama mimarisini ve organizasyon izolasyonunu koru.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, settings_screen.dart ve zorunlu auth, oturum ve güvenlik dosyalarını incele.
- Önceki PDD belgelerini topluca okuma.
- Mevcut servisleri yeniden kullan.
- Yeni tablo, migration veya bağımlılık ekleme. Zorunluysa gerekçesini bildir ve onay bekle.
- Gereksiz refactoring yapma.
- CRM entegrasyonu yapma.
- Bildirim tercihlerini henüz geliştirme.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Profile/024-04-05-account-security-and-session-management.md`



İki aşamayı ayrı ayrı prompt indeksine ekle.



En fazla 5 maddelik kısa sonuç raporu ver. Güvenlik ve veri sınırlılıklarını belirt ve dur. PDD-024.6 aşamasına geçme.
