# PDD-028 güvenli mobil oturum yönetimi doğrulama ve kapanış raporu

> [PDD-033.01](../../prompts/033-01-session-policy.md) geçerlidir. Aşağıdaki sonuçlar tarihseldir. Soğuk başlangıçta eski oturum açılmaz ve e-posta gösterilmez. Arka plandan dönüşte PDD-028.8 doğrulaması sürer.

22 Aralık 2026 · **PARTIAL — kapanış açık**

[Birleşik görev metni](../../prompts/028-11-12-session-tests-closure.md) ve [PDD indeksi](../../prompts/README.md)

## Sonuçlar

Hedeflenen 97 farklı test örneğinin 96'sı geçti. Bir Flutter testi başarısız. Sayılar her örneğin son sonucunu gösteriyor. Parametreli örnekler ayrı sayıldı. Başarılı testler tekrar sayılmadı.

| Kapsam | Geçti | Başarısız | Hata | Atlandı |
|---|---:|---:|---:|---:|
| CRM backend | 15 | 0 | 0 | 0 |
| Mobil backend birim | 4 | 0 | 0 | 0 |
| Mobil backend PostgreSQL ve MockMvc | 19 | 0 | 0 | 0 |
| Flutter birim ve widget | 58 | 1 | 0 | 0 |
| Toplam | 96 | 1 | 0 | 0 |

- CRM ve mobil backend Maven test aşamasında derlendi. CRM'de AuthControllerTest (7), CrmUserDetailsServiceTest (5), MobileInitialPasswordTest (1) ve yeni MobileSessionAccessTest (2) geçti. CRM üretim kodu değişmedi.
- Mobil backend'de TokenServiceTests (3), CrmInitialPasswordTests (1) ve AuthenticationIntegrationTests içinden 19 örnek geçti. İlk denemede yerel sağlayıcı yüklenemediği için 18 entegrasyon örneği başlamadı. İzole ayarlarla 17 geçti, 1 başarısız oldu. Düzeltmeden sonra başarısız örnek ve yeni tekrarlı çıkış testi geçti.
- Flutter'da auth_repository_test.dart, login_screen_test.dart, maintenance_screen_test.dart ve fault_service_screen_test.dart ilk koşuda 40/45 geçti. Beş başarısız testin dördü düzeltmeler sonrası geçti. Yeni session_lifecycle_test.dart içindeki 14 örnek geçti. İlk sekiz örnekten sonra takılan widget süreci kapatıldı. Başlangıç verisi doğrudan hazırlanarak tamamlanamayan dört örnek yeniden çalıştırıldı. İki ek HTTP ve çevrimdışı açılış kontrolü de geçti.
- `flutter analyze --no-pub` ilk çalışmada 2 uyarı ve 8 bilgi, son çalışmada 0 hata, 0 uyarı ve 2 bilgi üretti. Çıkış kodu 1. customer_detail_provider.dart satır 46 ve notification_provider.dart satır 95 kapsam dışında bırakıldı.
- `flutter build apk --debug --no-pub` başarılı. Son HTTP düzeltmelerinden sonra APK yeniden derlendi. Uygulama cihaza yüklenmedi.

### Başarısız ve çalıştırılmayan kontroller

**Başarısız** — login_screen_test.dart içindeki `cold launch with saved tokens and offline backend requires a password` testi yanıtı tamamlamadan pumpAndSettle bekliyor ve zaman aşımına uğruyor. Sonraki beklentileri başlangıçta logout ve token silme. Bunlar PDD-028.7 ile çelişiyor. Test ve beklentileri korundu. Yeni çevrimdışı açılış testi bağlantı hatasını gerçekten döndürerek kayıtlı çiftin korunmasını, doğrulama öncesi erişimin engellenmesini ve tekrar denemeyi doğruladı.

**Atlanan** — seçilen testlerde 0. **Çalıştırılmayan** — canlı CRM ile uçtan uca giriş ve iptal, gerçek Android güvenli depolama ve işletim sistemi süreç sonlandırma senaryoları. Tam proje test paketleri ve emülatör entegrasyon testleri kapsam dışı.

## Aşama tablosu

| PDD | Durum | Kanıt ve sınır |
|---|---|---|
| 028.1 | TAMAM | Mevcut oturum akışının statik incelemesi |
| 028.2 | PASS | Eş zamanlı yenilemede tek kazanan, tekrar kullanım sonrası iptal, dış işlem geri alındığında iptalin korunması, bilinmeyen token ve bağımsız cihaz |
| 028.3 | KISMİ | CRM denetleyicisi ve mobil sürüm karşılaştırması ayrı test edildi. Canlı iki sistem birlikte çalıştırılmadı. |
| 028.4 | PASS | Eş zamanlı ve gecikmiş 401, tek tekrar, çıkış sırasında gecikmiş refresh |
| 028.5 | PASS | HTTP durum ve kod eşleşmesi, normal 403, ağ kesintisi, 503 ve belirsiz yenileme için hedefli testler |
| 028.6 | MANUEL DOĞRULAMA BEKLİYOR | Depo sınırında kesintili yazma testi geçti. Android Keystore fiziksel cihazda denenmedi. |
| 028.7 | KISMİ | Yeni geri yükleme ve çevrimdışı tekrar deneme testleri geçti. Eski açılış testi başarısız. |
| 028.8 | MANUEL DOĞRULAMA BEKLİYOR | Widget dönüşü ve sağlayıcıda erişim engeli geçti. Cihaz yaşam döngüsü bekliyor. |
| 028.9 | MANUEL DOĞRULAMA BEKLİYOR | Bakım, arıza ve servis için başarısız kayıt, geri yükleme ve kapsam izolasyonu bellek içi depo ile geçti. |
| 028.10 | KISMİ | Yerel çıkış ve çevrimiçi iptal geçti. Çevrimdışı iptalin otomatik tamamlanması desteklenmiyor. |
| 028.11 | KISMİ | 96/97 geçti. Analiz çıkışı 1. |
| 028.12 | RAPOR HAZIR | Kapanış, kalan doğrulamalar ve sözleşme kararları nedeniyle açık. |

## Oturum mimarisi ve düzeltmeler

CRM sağlayıcısı personelin kimliğini ve erişimini doğrular. İlk zorunlu parola değişimi tamamlanmadan mobil erişim verilmez. Mobil backend kendi JWT ve refresh çiftini üretir. CRM Web oturumu ayrıdır. Mobil sunucu imza, süre, organizasyon, kullanıcı, cihaz ve oturum kaydını kontrol eder. CRM bağlantılı hesaplarda güncel personel ve şirket erişimi ile organizasyon ve parola sürümleri de karşılaştırılır. CRM testlerinde bağımlılıklar taklit edildi. Mobil testlerde PostgreSQL gerçek, CRM sürüm yanıtları ve geçici hata benzetimdir.

Flutter açılışta ve ön plana dönüşte profil doğrular. Eş zamanlı çağrılar aynı yenileme sonucunu paylaşır. Geç gelen 401 güncel tokenla en fazla bir kez yeniden denenir. Yenileme yanıtında HTTP durumuyla backend kodu birlikte aranır. Belirsiz yanıt eski refresh tokenın yeniden gönderilmesini engeller. **Yanıt kaybolduğunda yeniden giriş gerekebilir.** Genel 500 eşlemesi [API sözleşmesine](03-api-contract.md) göre düzeltildi.

Android tarafında anahtar Keystore'da, AES/GCM ile şifreli çift yedekleme dışında tek atomik dosyada tutulur. Taslaklar sunucu, şirket, kullanıcı, rol, görev, form türü ve sürüme göre ayrılır. Okuma için sunucudan düzenlenebilir form alınır. Başarılı kayıt ve sürüm artışı doğrulanmadan yerel taslak silinmez. Farklı sürümdeki taslak otomatik birleştirilmez.

İmzalı ve aynı kullanıcı, organizasyon ve oturuma ait tekrarlı çıkış artık önceki iptal nedenini koruyarak 204 döner. Yetkisiz çıkış 401 kalır. Çevrimdışı çıkışta aktif çift temizlenir ve ayrı bir şifreli alanda yalnızca doğrulanamayan çıkış bildirimi tutulur. Bu bildirim yetki vermez. Mevcut logout uç noktası Bearer kimliği ister. Bağımsız iptal belgesi bulunmadığından bağlantı dönünce eski oturum otomatik iptal edilemez. Yeni oturum bu amaçla kullanılmaz. Sunucudaki eski oturum iptal veya süre sonuna kadar açık kalabilir.

## Migration ve çalışma ortamı

PostgreSQL 17 için geçici dizinde ayrı, yalnızca yerel bağlantı kabul eden bir küme ve elevora_auth_test oluşturuldu. Flyway boş şemada 13 migration uyguladı. Sonraki doğrulama 13 migration için başarılı oldu. V12 ve V13 geçmiş kayıtlarında başarı görüldü.

- V12 kullanılmış refresh özeti tablosunu, oturum ilişkisini ve indeksini oluşturdu. İndeks ve tekrar kullanım davranışı doğrulandı.
- V13 CRM sürüm sütunlarını ve ck_ot_crm_versions kısıtını oluşturdu. Sürümü eksik eski CRM oturumlarını hedefleyen güncelleme incelendi. Boş şemada eski üretim kayıtlarının dönüşümü sınanmadı.

Geliştirme ve CRM veritabanlarına migration uygulanmadı. Flyway clean ve geçmiş değişikliği yapılmadı. Mevcut testlerin veri hazırlığı yalnızca yeni izole kümede çalıştı. Geçici küme durduruldu, dosyaları silinmedi. Test ve derleme süreçleri kapandı. Kullanıcının süreçlerine ve emülatörüne müdahale edilmedi.

## Kapanış için gerekenler

1. Eski başlangıç testinin beklentisini PDD-028.7 ile uyumlu hale getirmek için açık karar alınmalı. Başarısız test bu çalışmada değiştirilmedi.
2. Gerçek cihazda Keystore erişimi, AES/GCM kayıtları, yedek dışlama, kesintili yazma, süreç sonlandırma ve yeniden açılış doğrulanmalı. Açık üç formda ağ kesintisi, arka plan dönüşü, kullanıcı değişimi ve taslak geri yükleme gözlenmeli.
3. Ayrı test ortamında CRM parola ve organizasyon sürüm değişiklikleri, erişim kaldırma ve CRM kesintisi mobil istemciyle birlikte doğrulanmalı.
4. Çevrimdışı sunucu iptali için bağımsız ve yalnızca ilgili oturumu iptal edebilen bir sözleşme gerekir. Bu çalışmada yeni iptal sistemi kurulmadı.
