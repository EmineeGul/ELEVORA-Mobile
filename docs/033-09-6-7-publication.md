# ELEVORA Mobile yayın kontrolü

30.12.2026 · **BLOCKED** · Belge ve yapılandırma incelemesi. Play Console hesabı, canlı servis ve imzalı paket doğrulanmadı.

## Google Play mağaza metni (tr-TR)

**Uygulama adı** — ELEVORA Mobile

**Kısa açıklama**

Bakım ve arıza görevlerini takip edin, servis raporlarını onaya gönderin.

**Tam açıklama**

ELEVORA Mobile, saha personelinin bakım ve arıza görevlerini kaydetmesine, yöneticilerin servis raporlarını incelemesine yardımcı olur. Giriş yapmak için kurumunuzun sağladığı bir hesap gerekir. Kullanabileceğiniz özellikler görevlerinize ve hesap yetkilerinize bağlıdır.

Size atanan görevleri açın, müşteri bilgilerini inceleyin ve çalışmaya başlayın. Bakım kontrol listesini doldurun, arıza tespitlerinizi ve yaptığınız işlemleri kaydedin. Gerektiğinde görev kaydına fotoğraf veya PDF ekleyin.

Servis raporunu gözden geçirin ve teslim bilgilerini kaydedin. Müşteri imzası alın veya görev kuralları izin veriyorsa imza alınamama gerekçesini belirtin. Raporu yönetici onayına gönderin ve önceki değerlendirmeleri onay geçmişinden takip edin.

## Yayın kontrol listesi

İşaretlenmemiş maddeler için doğrulama bekleniyor. Mağaza metnine aşağıdaki iç kontrolleri eklemeyin.

### KVKK ve gizlilik — BLOCKED

- [ ] Veri sorumlusunun unvanını, varsa temsilcisini, başvuru adresini ve iletişim kanalını doğrulayın. Personel, müşteri ve imza sahibi için amaç, toplama yöntemi, hukuki sebep, alıcılar, aktarım amacı ve ilgili kişi haklarını veri toplanırken açıklayın. Aydınlatmayı varsa açık rızadan ayrı sunun. [KVKK aydınlatma yükümlülüğü](https://www.kvkk.gov.tr/Icerik/2033/Aydinlatma-Yukumlulugu-)
- [ ] Barındırma ve hizmet sağlayıcı rollerini, varsa yurt dışı aktarım koşullarını, saklama sürelerini, silme ve imha sürecini kurumla kesinleştirin. [Uygulamadaki taslakları](../frontend/lib/core/constants/privacy_documents.dart) onaylı metinlerle güncelleyin.
- [ ] Uygulama veya yayıncı adını ve gizlilik iletişim kanalını içeren politikayı herkese açık, girişsiz, coğrafi kısıtsız, ziyaretçinin değiştiremediği HTTPS HTML sayfasında yayımlayın. Console URL’sini ve uygulama içi metni karşılaştırın. Giriş öncesi ve ayarlardan erişimi cihazda sınayın. [Play kullanıcı verileri](https://support.google.com/googleplay/android-developer/answer/10144311)

### Data Safety — BLOCKED

- [x] [Veri envanterinde](033-07-privacy.md) cihaz dışına toplama var. Hesap ve kurulum kimlikleri, e-posta, görev etkinliği, aramalar, teslim bilgileri, imza, fotoğraf ve dosya akışları listelendi.
- [ ] Her veri türü için amaç, zorunluluk, geçici işleme ve paylaşımı tüm dağıtılan sürümler ve SDK’larla karşılaştırın. Harita, arama, dışa aktarma ve sunucu aktarımlarında alıcıları doğrulayın. Paylaşım yok veya tüm aktarım şifreli seçeneklerini kanıtsız işaretlemeyin. [Data Safety formu](https://support.google.com/googleplay/android-developer/answer/10787469)
- [ ] Mevcut giriş akışında kayıt görülmedi. Tüm sürümlerde doğrulayın. Uygulama içinden hesap oluşturma veya kayda yönlendirme varsa uygulama içi ve web üzerinden silme talebi sunun. Çıkış hesap silmez. Silme sorularını gerçek uygulamaya göre yanıtlayın. [Hesap silme](https://support.google.com/googleplay/android-developer/answer/13327111)

### Play Console ve paket — BLOCKED

- [x] Türkçe ad ve açıklamalar hazır. Paket kimliği `com.elevora.elevora_mobile`, proje sürümü `1.0.0+1`.
- [ ] Yayıncı ve geliştirici hesabı doğrulamasını, destek e-postasını, kategori, ülkeler ve dağıtım modelini tamamlayın. Simge, tanıtım grafiği ve kişisel veri içermeyen gerçek ekran görüntülerini ekleyin. [Mağaza bilgileri](https://support.google.com/googleplay/android-developer/answer/9859152) ve [görseller](https://support.google.com/googleplay/android-developer/answer/1078870)
- [ ] Reklam, hedef kitle, içerik derecelendirmesi, izinler ve geçerli diğer beyanları tamamlayın. Kısıtlı ekranlar için gerçek müşteri verisi içermeyen, tekrar kullanılabilir inceleme hesabını ve İngilizce talimatları yalnızca Console üzerinden sağlayın. [Uygulama içeriği](https://support.google.com/googleplay/android-developer/answer/9859455) ve [inceleme erişimi](https://support.google.com/googleplay/android-developer/answer/15748846)
- [ ] Onaylı üretim HTTPS adresini ve TLS bağlantısını doğrulayın. Yükleme anahtarını ve parolayı depo dışında tutun. Play App Signing kaydını ve yükleme sertifikasını eşleştirin. İmzalı AAB, benzersiz versionCode, birleşik izinler, [hedef API 36 veya üstü](https://support.google.com/googleplay/android-developer/answer/11926878) ve [16 KB sayfa uyumluluğunu](https://developer.android.com/guide/practices/page-sizes) son pakette kontrol edin.
- [ ] Hesaba uygulanan test ve üretim erişimi koşullarını Console’da doğrulayın. Ön yayın raporunu inceleyin. PDD-033.09.3 kapsamındaki yedi manuel senaryo ve gerçek CRM aktarımı hâlâ PARTIAL. Doğrulamadan yayın başlatmayın.
