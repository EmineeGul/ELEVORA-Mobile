# Veritabanı güvenliği ve yaşam döngüsü

Backend tenantı doğrulanmış oturumdan çözer ve her liste, detay, dosya, güncelleme ve CRM çağrısında yeniden uygular. Yöneticinin kapsamı kendi şirketidir. Saha personelinde güncel atama ve işlem izni ayrıca aranır. Atama değişince önceki aktör kaydı korunur ve okuma hakkı yeniden değerlendirilir. Tenant kapsamlı FK’ler hatalı yazmayı önler. Okuma izolasyonu tenant koşullu sorgulara ve servis yetkilendirmesine dayanır.

RLS ikinci savunma katmanı olabilir. Bağlantı havuzunda transaction kapsamlı tenant ayarı, servis rolleri ve sistem işleri, tablo sahibi ve BYPASSRLS davranışı, erişim politikası ve çapraz tenant testleri gerekir. PDD-003’te RLS etkinleştirme kararı verilmedi.

## Tablo bazında yetki

A şirket yöneticisi, S saha personeli, B Mobile Backend’in kısıtlı servis görevleri, İ onaylı ve denetlenen imha işlevidir. A ve S bütün işlemleri backend üzerinden yapar. S için görev erişimi atama ve iş durumuna, kişisel kayıtlar kendi hesabına bağlıdır. Tablolardaki oluşturma ve güncelleme sütunları kullanıcıların başlatabileceği işlevleri de gösterir. “İ” olası fiziksel imhanın kapsamını belirtir ve onaylı saklama politikasını gerektirir.

| Tablo | Kişisel / hassas veri | Oluşturma | Okuma | Güncelleme | Silme ve geçmiş |
| --- | --- | --- | --- | --- | --- |
| organizasyonlar | Ticari profil, şahıs şirketinde kişisel olabilir | B CRM eşitleme | B, A ve S için kimlik bağlamı | B CRM eşitleme | Pasifleştirme, bağımlılıklar çözüldükten sonra İ |
| kullanicilar | Ad, e-posta, telefon, profil ve erişim | B CRM eşitleme | A personel özeti, S kendisi | B CRM alanları, A/S kendi izinli profili | Pasifleştirme ve iptal, İ minimizasyon |
| roller | Kişisel veri yok | B kontrollü sözlük | B, A/S kendi rolü | B kontrollü sözlük | Başvurulan sözlük korunur, İ |
| kullanici_rolleri | Kişiye bağlı yetki | B CRM eşleme | B, A yetkili personel özeti, S kendi rolü | B CRM eşleme | Yetki geri alımında B ilişkiyi kaldırır, işlem geçmişi korunur |
| mobil_oturumlar | Hash, kullanıcı ve cihaz bağlantısı | B giriş | B, kullanıcıya gerekli oturum sonucu | B yenileme ve iptal, A/S kendi çıkışı | İptal/sona erme, İ hash ve kayıt imhası |
| mobil_cihazlar | Cihaz kimliği ve hassas push tokenı | B, A/S kendi kayıtları | B, izinli kendi cihaz özeti | B, cihaz etkinliği ve token yenileme | Devre dışı bırak ve tokenı temizle, sonra İ |
| gorevler | Personel bağı ve açıklamadaki olası kişisel veri | B CRM izdüşümü, A CRM komutu | A şirketi, S atanmış | B CRM eşitleme/yetkili iş akışı, A CRM atama, S yerel durum | İptal/kapanışla koru, İ |
| gorev_islem_gecmisi | Aktör ve olay metni | B eklemeli | A, S yetkili görevde | Eklemeli | Normal erişimde silme yok, İ |
| bakim_formlari | Teknisyen ve olası saha kişisel verisi | S atanmış görev | A, S atanmış | S taslak, B dondurma | Revizyon korunur, İ |
| ariza_mudahale_formlari | Teknisyen ve saha açıklaması | S atanmış görev | A, S atanmış | S taslak, B dondurma | Revizyon korunur, İ |
| kontrol_listeleri | Görev bağı ve olası serbest metin | B şablon örneği | A, S atanmış | B etkin taslak akışı | Gönderim görüntüsü korunur, İ |
| kontrol_listesi_maddeleri | Olası serbest metin | B şablon örneği | A, S atanmış | B etkin taslak akışı | Gönderim görüntüsü korunur, İ |
| kontrol_listesi_cevaplari | Aktör ve olası kişisel açıklama | S atanmış görev | A, S atanmış | S güncel taslak yanıtı | Gönderim görüntüsü korunur, İ |
| kullanilan_malzemeler | Saha aktörü, ticari maliyet | S atanmış görev | A, S atanmış ve maliyet izni kapsamında | S taslak, izinli alanlar | Gönderim görüntüsü korunur, İ |
| saha_notlari | Aktör ve olası kişisel serbest metin | S atanmış görev | A, S atanmış | S kendi taslağı | Gönderim görüntüsü korunur, İ |
| saha_fotograflari | Görsel, özel nesne anahtarı ve aktör | S atanmış görev | A, S görev yetkili, URL ayrı denetlenir | B aktarım bilgisi | İ, nesne ve metadata birlikte ele alınır |
| musteri_imzalari | İmzalayan adı, imza ve özel nesne anahtarı | S atanmış revizyon | A ve S gerekli görev yetkisiyle | B aktarım bilgisi | İ, revizyon bağını ve saklama yükümlülüğünü gözetir |
| onay_islemleri | Aktör, karar ve anlık görüntü | S gönderir, B kaydeder | A, S yetkili görevde | A karar talebi, B CRM doğrulaması | Gönderim ve tarihçe korunur, İ |
| bildirimler | Alıcı ve olası kişisel mesaj | B olay üretimi | A/S kendi bildirimi | A/S kendi okuma durumu | İ |
| bildirim_tercihleri | Kullanıcı tercihi | A/S kendi, B kaydeder | A/S kendi | A/S kendi | İ, hesap yaşam döngüsü |
| entegrasyon_kuyrugu | Aktör, iş referansları ve sınırlı gövde | B | B kısıtlı işleyici, kullanıcıya alan bazlı sonuç | B lease ve teslimat bilgisi | İ, yeniden teslimat ve tekilleştirme bağı korunur |
| entegrasyon_kayitlari | Dolaylı iş kimliği ve sınırlı tanı | B eklemeli | B kısıtlı operasyon erişimi | Eklemeli | İ, hata ve denetim politikası |

## Hassas veriler

- CRM parola ve hashleri CRM sınırındadır. Refresh token için yüksek entropili değer ve backend’de yalnız doğrulama özeti tutulur. Yenilemede rotasyon, iptal ve tekrar kullanım yönetimi sonraki kimlik protokolünde tanımlanır. Tarafların isteklere ham token değeriyle log yazması engellenir.
- Push tokenı geri alınabilir şifreleme ile korunur. Yalnız bildirim servisi çözebilir. Cihaz iptali ve sağlayıcı geçersizlik olayında token düşürülür. Kilit ekranındaki içerik asgari tutulur.
- Dosya ve imza nesneleri özel kapsamda tutulur. Nesne anahtarı doğrudan erişim yetkisi vermez. Tenant ve görev kontrolünden geçen backend aktarımı veya kısa ömürlü yetkili erişim tasarlanır. MIME, boyut ve checksum sunucuda doğrulanır. İmza teslim kaydıdır. Nitelikli elektronik imza iddiası taşımaz.
- Kuyruk ve loglar için alan izin listesi uygulanır. Ham HTTP içerikleri, başlıklar, parola/hash, token, medya ve gereksiz kişisel veri saklanmaz. Kullanıcıya sanitize edilmiş hata kodu sunulur. REST servis kimliği ve servisler arası yetki PDD-004 öncesi sözleşmede doğrulanmalıdır.
- Saklama süreleri, imha onayı, yasal saklama istisnaları, nesne/yedek yaşam döngüsü ve anonimleştirme kuralları açık karardır. Teknik erişim, imha ve istisnalar denetlenebilir olmalıdır. Süreler PDD-002’de belirlenmemiştir.
