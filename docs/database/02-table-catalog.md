# Tablo kataloğu

## organizasyonlar

CRM şirket kimliğini ve erişim durumunu yerel tenant köküne eşler.

| Özellik | Tasarım |
| --- | --- |
| Modül | Kimlik |
| Veri sahibi | CRM → mobil eşleme |
| Primary key | `id` |
| İlişkili tablolar | `kullanicilar`, `kullanici_rolleri`, `mobil_oturumlar`, `mobil_cihazlar`, `gorevler`, `gorev_islem_gecmisi`, `bakim_formlari`, `ariza_mudahale_formlari`, `kontrol_listeleri`, `kontrol_listesi_maddeleri`, `kontrol_listesi_cevaplari`, `kullanilan_malzemeler`, `saha_notlari`, `saha_fotograflari`, `musteri_imzalari`, `onay_islemleri`, `bildirimler`, `bildirim_tercihleri`, `entegrasyon_kuyrugu`, `entegrasyon_kayitlari` |
| Gereksinimler | FR-004, FR-064, NFR-009, NFR-010, DR-001, DR-011, BR-001, BR-004, BR-006 |
| Yaşam döngüsü | CRM durumuyla pasifleştirilir, geçmişin tenant kökü korunur. |

## kullanicilar

CRM hesabını mobil profil ve oturum iptali bilgileriyle eşler.

| Özellik | Tasarım |
| --- | --- |
| Modül | Kimlik |
| Veri sahibi | CRM kimliği / mobil profil |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanici_rolleri`, `mobil_oturumlar`, `mobil_cihazlar`, `gorevler`, `gorev_islem_gecmisi`, `bakim_formlari`, `ariza_mudahale_formlari`, `kontrol_listesi_cevaplari`, `kullanilan_malzemeler`, `saha_notlari`, `saha_fotograflari`, `musteri_imzalari`, `onay_islemleri`, `bildirimler`, `bildirim_tercihleri`, `entegrasyon_kuyrugu` |
| Gereksinimler | FR-001, FR-002, FR-003, FR-004, FR-005, FR-013, FR-061, FR-062, FR-064, FR-065, NFR-007, NFR-009, NFR-010, NFR-011, NFR-019, DR-001, DR-005, DR-011, BR-001, BR-002, BR-003, BR-004, BR-005, BR-006, BR-007 |
| Yaşam döngüsü | CRM pasifliği ve mobil erişim iptalinde oturumlar kapatılır, geçmiş için kimlik korunur. |

## roller

İki ortak mobil rolün adlandırılmış sözlüğünü tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Yetkilendirme |
| Veri sahibi | Mobil sözlük |
| Primary key | `id` |
| İlişkili tablolar | `kullanici_rolleri` |
| Gereksinimler | FR-005, NFR-009, DR-001, BR-003 |
| Yaşam döngüsü | Sürüm kontrollü genel sözlük, başvurulan rol saklanır. |

## kullanici_rolleri

CRM yetkisinden türetilen mobil rol eşlemesini tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Yetkilendirme |
| Veri sahibi | CRM yetkisi → mobil eşleme |
| Primary key | `organizasyon_id, kullanici_id, rol_id` |
| İlişkili tablolar | `roller`, `organizasyonlar`, `kullanicilar` |
| Gereksinimler | FR-005, FR-013, FR-064, NFR-009, NFR-010, DR-001, DR-011, BR-003, BR-004 |
| Yaşam döngüsü | Yetki eşitlemesinde atomik değiştirilir, karar süreçlerinde aktör kimliği saklanır. |

## mobil_oturumlar

Cihaz başına oturum, yenileme doğrulaması ve iptal bilgisi tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Kimlik |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `mobil_cihazlar`, `organizasyonlar`, `kullanicilar` |
| Gereksinimler | FR-001, FR-002, FR-003, FR-004, FR-006, FR-007, FR-063, NFR-007, NFR-009, NFR-018, DR-001, DR-011, BR-003, BR-004, BR-005, BR-006, BR-007 |
| Yaşam döngüsü | İptal veya süre sonu, politika uyarınca hash ve oturum kaydı imhası. |

## mobil_cihazlar

Kullanıcı cihazlarını ve push adreslemesini tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Kimlik |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `mobil_oturumlar`, `organizasyonlar`, `kullanicilar` |
| Gereksinimler | FR-006, FR-007, FR-058, FR-059, FR-060, NFR-009, NFR-018, NFR-019, DR-001, DR-011, BR-004, BR-006 |
| Yaşam döngüsü | Devre dışı bırakma, push tokenı temizliği ve oturum iptali. |

## gorevler

CRM görevinin yetki kapsamlı mobil çalışma izdüşümünü tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Görev |
| Veri sahibi | CRM iş kaydı / mobil iş alanı |
| Primary key | `id` |
| İlişkili tablolar | `kullanicilar`, `organizasyonlar`, `gorev_islem_gecmisi`, `bakim_formlari`, `ariza_mudahale_formlari`, `kontrol_listeleri`, `kullanilan_malzemeler`, `saha_notlari`, `saha_fotograflari`, `musteri_imzalari`, `onay_islemleri`, `bildirimler`, `entegrasyon_kuyrugu` |
| Gereksinimler | FR-008, FR-009, FR-010, FR-012, FR-013, FR-014, FR-015, FR-016, FR-017, FR-018, FR-025, FR-027, FR-028, FR-029, FR-030, FR-031, FR-040, FR-041, FR-042, FR-050, FR-065, NFR-009, NFR-010, NFR-011, NFR-012, NFR-017, DR-002, DR-003, DR-004, DR-005, DR-011, DR-012, BR-001, BR-002, BR-008, BR-013, BR-015 |
| Yaşam döngüsü | CRM değişikliğiyle güncellenir, iptal ve kapanış geçmişi korunur. |

## gorev_islem_gecmisi

Saha işlemlerini ve CRM’den gelen durum değişikliklerini zaman sırasıyla saklar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Görev |
| Veri sahibi | Mobil, CRM olay izdüşümü |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler` |
| Gereksinimler | FR-018, FR-020, FR-024, FR-039, FR-065, NFR-010, NFR-011, DR-005, DR-010, DR-011, BR-002, BR-012, BR-013 |
| Yaşam döngüsü | Eklemeli olay geçmişi, erişim ve saklama politikasına tabi. |

## bakim_formlari

Bakım işlemini ve her gönderim revizyonunu ayrı satır olarak saklar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Bakım |
| Veri sahibi | Mobil form / CRM kabulü |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler`, `musteri_imzalari`, `onay_islemleri` |
| Gereksinimler | FR-026, FR-029, FR-031, FR-033, FR-034, FR-038, FR-039, NFR-010, NFR-011, NFR-012, NFR-017, DR-004, DR-010, DR-011, DR-012, DR-013, BR-002, BR-011, BR-013, BR-015 |
| Yaşam döngüsü | Taslak düzenlenir, gönderilmiş sürüm korunur. |

## ariza_mudahale_formlari

Arıza müdahalesini ve her gönderim revizyonunu ayrı satır olarak saklar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Arıza |
| Veri sahibi | Mobil form / CRM kabulü |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler`, `musteri_imzalari`, `onay_islemleri` |
| Gereksinimler | FR-026, FR-041, FR-043, FR-045, FR-046, NFR-010, NFR-011, NFR-012, NFR-017, DR-010, DR-011, DR-012, BR-002, BR-011, BR-013, BR-015 |
| Yaşam döngüsü | Taslak düzenlenir, gönderilmiş sürüm korunur. |

## kontrol_listeleri

Bir göreve uygulanan kontrol şablonunun örneğini tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Saha |
| Veri sahibi | Mobil, CRM şablon girdisi olabilir |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `gorevler`, `kontrol_listesi_maddeleri` |
| Gereksinimler | FR-019, FR-022, FR-032, NFR-010, NFR-011, DR-006, DR-011, DR-013, BR-002, BR-009 |
| Yaşam döngüsü | Görev ömrü boyunca saklanır, gönderim anı görünümü korunur. |

## kontrol_listesi_maddeleri

Listenin sıralı ve zorunluluk bilgisi taşıyan maddelerini tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Saha |
| Veri sahibi | Mobil, CRM madde girdisi olabilir |
| Primary key | `id` |
| İlişkili tablolar | `kontrol_listeleri`, `organizasyonlar`, `kontrol_listesi_cevaplari` |
| Gereksinimler | FR-019, FR-022, FR-032, NFR-010, NFR-012, DR-006, DR-011, DR-013, BR-002, BR-009 |
| Yaşam döngüsü | Aktif listeyle yaşar, geçmiş tanım gönderimde dondurulur. |

## kontrol_listesi_cevaplari

Kontrol maddesinin görevdeki güncel yanıtını ve aktörünü tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Saha |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `kontrol_listesi_maddeleri`, `organizasyonlar`, `kullanicilar` |
| Gereksinimler | FR-019, FR-022, FR-026, FR-032, NFR-010, NFR-011, NFR-012, DR-006, DR-011, DR-013, BR-002, BR-009, BR-011 |
| Yaşam döngüsü | Güncel yanıt değişebilir, gönderim anındaki değer saklanır. |

## kullanilan_malzemeler

Görevde tüketilen malzemenin miktarı ve varsa maliyetini tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Saha |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler` |
| Gereksinimler | FR-035, FR-038, NFR-010, NFR-011, NFR-012, DR-011, DR-013, BR-002, BR-013, BR-015 |
| Yaşam döngüsü | Taslak kalemi değişebilir, gönderim içeriği korunur. |

## saha_notlari

Göreve ait teknisyen notlarını tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Saha |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler` |
| Gereksinimler | FR-020, FR-034, FR-065, NFR-010, NFR-011, NFR-012, NFR-019, DR-010, DR-011, DR-013, BR-002, BR-013 |
| Yaşam döngüsü | Taslak düzenlenir, gönderim kopyasında önceki hali korunur. |

## saha_fotograflari

Operasyon fotoğrafının özel nesne referansını ve aktarım sonucunu tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Medya |
| Veri sahibi | Mobil, CRM kabul referansı olabilir |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler` |
| Gereksinimler | FR-021, FR-036, FR-044, FR-053, FR-054, FR-057, NFR-010, NFR-011, NFR-012, NFR-019, DR-007, DR-008, DR-011, DR-014, BR-002, BR-014 |
| Yaşam döngüsü | Özel nesne ile birlikte saklanır ve kontrollü imha edilir. |

## musteri_imzalari

Belirli bir bakım veya müdahale revizyonuna alınan teslim imzasını tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Medya |
| Veri sahibi | Mobil, aktarım kararı açık |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler`, `bakim_formlari`, `ariza_mudahale_formlari` |
| Gereksinimler | FR-037, FR-056, FR-057, NFR-010, NFR-011, NFR-012, NFR-019, DR-009, DR-011, BR-002, BR-014 |
| Yaşam döngüsü | Revizyonla birlikte saklanır, imha ilişkili nesneyi kapsar. |

## onay_islemleri

Gönderilen revizyonun içeriğini ve CRM değerlendirme geçmişini tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Onay |
| Veri sahibi | Mobil gönderim / CRM karar kaynağı |
| Primary key | `id` |
| İlişkili tablolar | `kullanicilar`, `organizasyonlar`, `gorevler`, `bakim_formlari`, `ariza_mudahale_formlari` |
| Gereksinimler | FR-008, FR-022, FR-023, FR-026, FR-059, FR-060, NFR-010, NFR-011, NFR-012, NFR-016, NFR-017, DR-006, DR-010, DR-011, DR-012, BR-008, BR-009, BR-010, BR-011, BR-012, BR-013, BR-015 |
| Yaşam döngüsü | Gönderim ve karar geçmişi korunur. |

## bildirimler

Kullanıcının görev, hatırlatma ve onay olaylarını uygulama içinde gösterir.

| Özellik | Tasarım |
| --- | --- |
| Modül | Bildirim |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler` |
| Gereksinimler | FR-058, FR-059, FR-060, NFR-010, NFR-011, NFR-019, DR-005, DR-010, DR-011, BR-001, BR-002, BR-011 |
| Yaşam döngüsü | Okuma bilgisi güncellenir, saklama politikasına göre imha edilir. |

## bildirim_tercihleri

Kullanıcının tek bildirim tercih kümesini tutar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Bildirim |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar` |
| Gereksinimler | FR-058, FR-059, FR-060, NFR-010, NFR-011, DR-001, DR-011, BR-004 |
| Yaşam döngüsü | Kullanıcı tercihleri değiştirir, profil kapanış politikasına bağlıdır. |

## entegrasyon_kuyrugu

CRM yazma komutunu, sürüm önkoşulunu ve teslimat denemelerini yönetir.

| Özellik | Tasarım |
| --- | --- |
| Modül | Entegrasyon |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `organizasyonlar`, `kullanicilar`, `gorevler`, `entegrasyon_kayitlari` |
| Gereksinimler | FR-012, FR-013, FR-018, FR-021, FR-022, FR-023, FR-038, FR-043, FR-046, NFR-010, NFR-016, NFR-017, NFR-018, NFR-019, DR-008, DR-011, DR-012, BR-008, BR-013, BR-014, BR-015 |
| Yaşam döngüsü | Terminal sonuca kadar işlenir, saklama kuralı komut tekilleştirmesini korur. |

## entegrasyon_kayitlari

Gelen ve giden her aktarımın sınırlı tanı bilgisini saklar.

| Özellik | Tasarım |
| --- | --- |
| Modül | Entegrasyon |
| Veri sahibi | Mobil |
| Primary key | `id` |
| İlişkili tablolar | `entegrasyon_kuyrugu`, `organizasyonlar` |
| Gereksinimler | FR-038, FR-043, FR-046, NFR-010, NFR-016, NFR-017, NFR-018, DR-011, DR-012, BR-015 |
| Yaşam döngüsü | Eklemeli ve temizlenmiş teknik aktarım geçmişi. |

Erişim ve kontrollü imha [güvenlik belgesinde](08-database-security.md) açıklanır.
