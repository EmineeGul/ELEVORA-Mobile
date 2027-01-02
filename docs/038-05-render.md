# PDD-038.05 · Render Free · PARTIAL

02.01.2027 · Yerel Maven paketleri ve iki Render Dockerfile imajı oluşturuldu. Mobil TokenServiceTests, FileContentTests ve CrmAssignmentEligibilityTests 6/6 geçti. CRM HealthControllerTest ve PhotoStorageTest 7/7 geçti. İlk çevrimdışı CRM paketleme denemesinde eklenti yüklenemedi. Aynı sürümlerle normal Maven paketlemesi geçti. Canlı başlatma, giriş, HTTPS ve dosya kalıcılığı denenmedi.

## Kurulum sırası

1. [Render](https://dashboard.render.com/) hesabını aç ve e-postanı doğrula. Ücretsiz çalışma alanında kal. Kart, ücretli disk veya ek veritabanı seçme.
2. Her proje için New → Web Service ekranında doğru kaynak depoyu ve sürümü kontrol et. Yerel değişiklikler Render’a kendiliğinden ulaşmaz. Kaynağın hazır olmadığı durumda dur.
3. İki serviste de Frankfurt, Docker, Free, depo kökü, `./backend/Render.Dockerfile`, Docker context `.`, Health Check Path `/api/health`, Auto-Deploy Off seç. Servis adları için elevora-crm-api ve elevora-mobile-api önerilir. Gerçek adresleri panelden doğrula.
4. Environment bölümünde her servise `SPRING_PROFILES_ACTIVE=production`, doğrudan Neon `DB_HOST`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD` gir. CRM için elevora_crm / elevora_crm_user, Mobil için elevora_mobile / elevora_mobile_user kullan. Kurulum rolünü bağlama. PORT değerini Render sağlar.
5. [Ortam değişkenleri tablosunu](038-02-render-neon.md) uygula. CRM’de JWT_ISSUER ve CRM_WEB_ORIGIN için gerçek değerler gerekir. APP_MOBILE_BASE_URL mobil API köküne, MOBILE_CRM_BASE_URL CRM API köküne gider. HTTPS adreslerine yol ekleme. Parolaları ve anahtarları yalnız ilgili servislerin gizli alanlarına gir. Platformun verdiği adresler kesinleşmeden karşılıklı çağrıları açma.
6. **Deploy Web Service veya Blueprint Apply öncesinde dur.** Dağıtım için ayrıca onay al. Önce eksik DB izinleri, demo giriş hesabı, kaynak sürümü ve dosya saklama kararını tamamla.
7. Onay sonrası [Render HTTPS](https://render.com/docs/web-services) adreslerinde geçerli sertifika, HTTP yönlendirmesi ve /api/health için 200 doğrula. Ardından iki yönlü yetkili aktarımı ve yetkisiz isteğin reddini dene. Telefon kabulünü [038.07](038-07-physical.md) ile ayrı kaydet.

## Ücretsiz depolama önerisi

[Render Free](https://render.com/docs/free) yerel dosyaları yeniden başlatma ve uyku sonrasında korumaz. İki servis aylık 750 saati paylaşır. [Supabase Free](https://supabase.com/pricing) kapsamında toplam 1 GB dosya alanı için CRM ve Mobil adına iki [özel bucket](https://supabase.com/docs/guides/storage/buckets/fundamentals) önerilir. Yalnız backend erişimi, ayrı yetkiler ve kurum denetimi kullan. Neon’da dosya referansını tut. Ücretsiz kota dolunca yazmayı durdur. Gerçek veriden önce saklama ve yedek politikasını doğrula. Mevcut servisler dosya sistemine yazıyor. Nesne depolama entegrasyonu mimari onay bekliyor. Hesap veya bucket oluşturulmadı.
