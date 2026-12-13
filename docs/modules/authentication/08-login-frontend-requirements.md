# Flutter giriş ekranı gereksinimleri

PDD-006, şirket admini ve saha personeli için ortak bir Türkçe giriş ekranı sağlar. Yerleşim onaylı 390 × 844 referansına dayanır. Orijinal ELEVORA PNG dosyası CRM’nin mevcut giriş ekranındaki asset’ten aynen alınır. Logo, marka, açıklama, form, destek ve alt bilgi gerçek Flutter widget’larıdır.

| Kimlik | PDD-006 kapsamı |
| --- | --- |
| FR-001, FR-002, FR-003, FR-004 | Tek form, Mobile Backend doğrulaması ve Türkçe erişim reddi. Gerçek CRM hesap doğrulaması CRM servisleri tamamlandığında yapılacak. |
| FR-005, BR-003, BR-004 | Başarılı e-posta ve parola girişinden sonra API yanıtındaki rol merkezi yönlendirmeye verilir. |
| FR-006, FR-007, NFR-008 | Soğuk başlangıçta giriş formu ve önceki oturumun yerel temizliği. Çıkışta yerel temizleme ve sunucuda oturumu sonlandırma girişimi. Uygulama çalışırken refresh rotasyonu. |
| NFR-003, NFR-012–NFR-014 | Kaydırılabilir form, Türkçe alan ve bağlantı hataları, eşzamanlı gönderim engeli ve yüklenme göstergesi. |
| NFR-006, NFR-007, NFR-018 | Canlı ortamda HTTPS, Android Keystore ile şifreli saklama ve parola saklanmaması. |

“Beni Hatırla” yalnızca e-postayı hatırlar. Yeni başlangıçta parola alanı boştur. Uygulama arka plandan döndüğünde çalışan oturum korunur. Şifre ve destek bağlantıları şirket yöneticisiyle iletişim açıklaması açar. [PDD-006-R01 sonuçları](18-login-and-session-behavior-revision.md)

[API sözleşmesi](03-api-contract.md) · [Mimari](09-login-frontend-architecture.md) · [PDD-006 arşivi](../../prompts/006-login-frontend.md)
