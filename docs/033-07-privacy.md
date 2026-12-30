# ELEVORA Mobile • PDD-033.07

**BLOCKED — yayın taslağı.** [Uygulamadaki üç metin](../frontend/lib/core/constants/privacy_documents.dart) giriş ekranından ve Profil ve Ayarlar → Gizlilik ve Yasal Bilgiler bölümünden çevrimdışı okunabilir. Metinleri açmak rıza veya sözleşme kabulü kaydetmez.

## Veri envanteri ve Google Play Data Safety taslağı

Cihaz dışına veri gönderiliyor **Evet**. Aşağıdaki yönler mobil istemciye göredir. Mobil API’ye gönderim toplama sayılır. Sunucudan yalnız görüntüleme için gelen bilgiler tek başına bu yönde toplama göstermez. [Play veri türleri ve istisnaları](https://support.google.com/googleplay/android-developer/answer/10787469)

| Play kategorisi | Akış ve saklama | Amaç ve zorunluluk |
|---|---|---|
| Kişisel bilgiler • e-posta, kullanıcı kimlikleri, diğer kişisel bilgiler | E-posta ve parola API’ye gider. Parola değişiminde yeni parola iletilir. Kullanıcı, kurum, rol ve oturum kimlikleri yetkilendirmede kullanılır. Sunucuda oturum ve yenileme özeti, cihazda şifreli oturum bulunur. | Hesap yönetimi ve güvenlik, giriş için zorunlu |
| Cihaz veya diğer kimlikler | Uygulama kurulum kimliği ve Android platformu API’ye gider, cihaz kaydıyla ilişkilendirilir. | Güvenlik ve hesap yönetimi, zorunlu |
| Kişisel bilgiler • ad, telefon, adres, e-posta | Personel kodu, profil, müşteri ve muhatap bilgileri API’den gelir. Kullanıcı seçerse telefon numarası çeviriciye, adres haritaya geçer. Teslim alan adı ve yetkisi sunucuya gönderilebilir. | Uygulama işlevi, teslim akışına bağlı. Telefon ve adresin harici kullanımı isteğe bağlı |
| Uygulama etkinliği • etkileşimler, uygulama içi aramalar | Görev işlemleri, durum, zaman ve bildirim okundu bilgisi API’ye gider. Müşteri araması sorgu parametresidir. Arama günlüklerinin tutulup tutulmadığı bilinmiyor. | İşlevsellik, görev kayıtları gerekli, arama isteğe bağlı |
| Uygulama etkinliği • kullanıcı içeriği ve diğer kişisel bilgiler | Formlar, yorum, servis raporu, imza görüntüsü veya imzasız teslim gerekçesi API’ye gider. İmza için biyometrik tanıma saptanmadı. | İşlevsellik ve teslim kanıtı, görev kuralına bağlı |
| Fotoğraflar ve videolar • fotoğraflar / Dosyalar ve belgeler | Seçilen fotoğraf, PDF, dosya adı ve açıklama API’ye yüklenir. Geçici kopyalar özel önbellekte kalabilir. İndirilen rapor kullanıcı seçimiyle cihaz dışına taşınabilir. | İşlevsellik, görev kanıtı zorunluluğu kontrol edilmeli |

**Cihazda saklama.** Android Keystore ve AES/GCM ile korunan oturum, bekleyen çıkış, hesap ve görev kapsamlı taslaklar ile sıradaki ekler yedek dışı alandadır. Çıkış kaydedilmemiş işi silmez. Önbellek kopyaları için silme denenir. Galeri asılları ve dışa aktarılan raporlar bu kapsamda değildir. İzin ve bağlantı durumu cihazda sorgulanır. GPS, rehber okuma, reklam veya analiz SDK’sı incelenen akışlarda görülmedi. Fotoğraf EXIF konumu ve sunucu IP günlükleri doğrulanmalı.

**Play Console kararları**

- Paylaşım **BLOCKED**. Kullanıcının beklediği arama, harita ve dışa aktarma işlemlerinin kullanıcı girişimli aktarım istisnasını doğrulayın. Kurum, yayıncı, barındırma ve varsa CRM arasındaki roller ile sunucudan sonraki aktarımlar netleşmeden “paylaşılmıyor” seçmeyin.
- Aktarım şifrelemesi için release mobil API HTTPS zorunlu. Üretim uçları ve tüm diğer ağ akışları doğrulanmadan genel “Evet” beyanını kesinleştirmeyin. Uçtan uca şifreleme iddiası yok.
- Kalıcı kayıtlar geçici işleme sayılmaz. Arama, parola ve günlükler için yalnız bellekte işleme kanıtı olmadan geçici seçmeyin. Kullanıcı veri toplamayı engelleyemiyorsa ilgili türü zorunlu işaretleyin. Yayındaki tüm sürüm ve SDK’ları birlikte inceleyin.

## Hesap ve veri silme

LoginScreen, AuthApi ve AuthController mevcut hesapla giriş ve parola değişimi sunuyor. Hesap oluşturma, kayıt bağlantısı veya silme talebi görülmedi. Başka dağıtım akışında da kayıt yoksa [Play hesap silme kuralındaki](https://support.google.com/googleplay/android-developer/answer/13327111) hesap oluşturma koşulu karşılanmıyor. Formdaki silme sorularını yine yanıtlayın. Kurumsal kullanım tek başına muafiyet sağlamaz.

Kayıt veya dış kayıt yönlendirmesi açılırsa uygulama içinde ve herkese açık web sayfasında hesap ve ilişkili verileri silme talebi sağlayın. Kimliği doğrulayın, hizmet sağlayıcılara iletin, tutulması gereken kayıtların neden ve sürelerini açıklayın. Çıkış veya hesabı askıya alma silme değildir. Şu an doğrulanmış silme kanalı yok. KVKK başvuruları ayrıca ele alınmalı.

## Yayın öncesi engeller

1. Veri sorumlusu, varsa temsilci, yayıncı, hizmet sağlayıcı, iletişim ve başvuru adresleri eksik. İlgili kişi grupları için dayanakları, alıcıları, yurt dışı aktarımları, saklama ve imha takvimini hukuk sorumlusuyla kesinleştirin. Müşteri ve imza sahibine veri alınırken ayrıca [aydınlatma](https://www.kvkk.gov.tr/Icerik/2033/Aydinlatma-Yukumlulugu-) sağlayın.
2. [Play kullanıcı verileri politikası](https://support.google.com/googleplay/android-developer/answer/10144311) için giriş gerektirmeyen, coğrafi kısıtsız, herkese açık, düzenlemeye kapalı HTML gizlilik politikası URL’si ve gerekiyorsa silme URL’si eksik. Üretim API adresi de bekleniyor.
3. Manuel kontrol bekliyor • Oturum açmadan ve ayarlardan üç metni çevrimdışı açın, küçük ekranda sonuna kaydırın ve kapatın.

Kod dayanakları • auth_models.dart, auth_repository.dart, task_api.dart, notification_api.dart, attachment_repository.dart, delivery_provider.dart, approval_history_api.dart, MainActivity.kt, SecureStore.kt ve mobil AuthServiceImpl.java.
