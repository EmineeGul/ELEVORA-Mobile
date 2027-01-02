# PDD-038.02 — Render + Neon

**PARTIAL** · [038.01](038-01-deployment.md) kapsamı iki backend’e genişletildi. Şablonlar çalıştırılmadı. Hesap açma, ödeme, dağıtım ve veri taşıma için önceden ayrı onay gerekir. Blueprint oluşturmak ilk dağıtımı başlatabilir.

## Onay sonrası kurulum

1. Her kaynak DB’nin PostgreSQL sürümünü, boyutunu, rollerini, uzantılarını ve dosya yollarını kaydet. Render’a yakın bölgede iki ayrı Neon projesi seç. Kaynakla uyumlu sürüm, ayrı DB ve ayrı roller kullan. Geri yükleme sahibini uygulama rolünden ayır. Uygulamaya gereken şema, tablo, fonksiyon ve dizi izinlerini ver.
2. Her deponun kökündeki render.yaml kendi backend/Render.Dockerfile dosyasını kullanır. Render panelinde her servis için DB_HOST yalnız doğrudan Neon DNS adı, DB_NAME yalnız veritabanı adı olmalı. DB_USERNAME ve DB_PASSWORD ilgili uygulama rolüne ait olmalı. JDBC 5432 ve verify-full ile Java güven deposunu kullanır. Sertifika hatasında doğrulamayı kapatma.
3. Aşağıdaki değerleri önceden belirle. Sırları yalnız Render ortamında sakla. JWT anahtarlarını birbirinden ve servis belirtecinden bağımsız, en az 32 rastgele bayttan Base64 üret. Mevcut oturumların yenilenmesi gerekebilir.

| Mobil | CRM | Değer |
|---|---|---|
| MOBILE_JWT_KEY | JWT_SECRET_BASE64 | Farklı JWT anahtarları |
| MOBILE_CRM_SERVICE_TOKEN | CRM_MOBILE_SERVICE_TOKEN | İki tarafta aynı güçlü rastgele servis belirteci |
| MOBILE_CRM_BASE_URL | APP_MOBILE_BASE_URL | Karşı servisin HTTPS kökü |
| — | JWT_ISSUER | Sabit CRM issuer adresi |
| — | CRM_WEB_ORIGIN | Tek HTTPS web kökü, sonunda / yok |

4. Gerçek servis adlarını doğrula. Render dış HTTPS trafiğini PORT üzerinden konteynere iletir. Yalnız production profilini kullan. Mobil native istemci ve sunucular arası istekler için tarayıcı CORS izni açılmaz. CRM web için VITE_API_BASE_URL CRM kökü, Flutter için MOBILE_PROD_API_BASE_URL mobil köküdür. CRM Strict çerezi için web ve API aynı site altında olmalı. Ayrı sağlayıcı adreslerinde yenileme engellenebilir.
5. Her iki GET /api/health yalnız süreç yanıtını gösterir. DB ve karşı servis erişimini ayrıca doğrula. Otomatik dağıtım kapalıdır. Mobil Flyway production profilinde kapalı, CRM Hibernate validate kullanır. Uyumlu şema olmadan başlatma.

## İki DB için geçiş ve geri dönüş

1. CRM crm_system_db ile mobil elevora_mobile_db adlarını kaynakta doğrula. Her birini ayrı pg_dump -Fc arşivine al. CRM fotoğraflarını ve mobil ekleri anahtarlarıyla ayrı kopyala. Şifreli, erişimi sınırlı depo dışında sakla ve sağlama toplamlarını kaydet. Rolleri ve izinleri ayrıca belgeleyip sırları dışarıda tut.
2. İzole boş hedeflerde doğrudan bağlantıyla pg_restore --no-owner --no-acl --exit-on-error kullanarak prova yap. İzinleri tekrar uygula. Tablo sayıları, kritik satırlar, diziler, kısıtlar, mobil Flyway geçmişi, CRM şema sürümü, organizasyon ve görev eşleşmeleri ile dosya özetlerini karşılaştır. Fark varsa dur.
3. Her iki kaynağın yazmalarını ve zamanlanmış işlerini birlikte durdur. Aynı kesinti penceresinde iki son yedeği ve dosyaları al. Temiz hedeflere yükle ve karşılaştırmayı tekrarla. İki servisi birlikte yönlendir. Eski kaynakları salt okunur koru.
4. Genel erişimden önce manuel olarak iki ağdan giriş, token yenileme, CRM görev atama, mobil rapor dönüşü, yetki izolasyonu ve yeniden başlatma sonrası dosya okuma kontrolü yap.
5. Hata halinde iki hedefte yazmaları ve işleri durdur. Hedeflerin yedeğini al. Yeni kayıt ve dosyaları iki sistemde uzlaştır. İki eski bağlantıyı, servis adreslerini ve dosya köklerini birlikte geri getir. Kontrollerden sonra yazmaları aç. Uzlaştırma tamamlanmadan hedefleri silme.

## Ücretsiz plan sınırları

- [Render Free](https://render.com/docs/free) çalışma alanı başına ayda 750 saat paylaşır. İki sürekli servis 30 günde 1440 saat ister. 15 dakika boşta uyku sonrası ilk çağrı mobilin 12 sn ve CRM giriş istemcisinin 3 sn okuma sınırını aşabilir. [Servis başına 512 MB ve 0,1 CPU](https://render.com/docs/blueprint-spec) rapor ve dosya işlemlerinde risklidir.
- **BLOCKED** · Ücretsiz disk geçicidir. Demo yolları /tmp/crm-photos ve /tmp/.elevora-mobile/files. Gerçek veriden önce iki ayrı kalıcı, UID 10001 tarafından yazılabilir alan bağla ve PHOTO_STORAGE_PATH ile MOBILE_FILES_ROOT değerlerini değiştir. Ücretli disk için önceden onay al.
- [Neon Free](https://neon.com/pricing) proje başına 1 GB depolama, ayda 100 CU-saat ve 5 GB çıkış sunuyor. Beş dakika hareketsizlikte işlem gücü uyur. CRM’nin 30 saniyelik arka plan işleri uyumayı geciktirebilir. Kotaları geçiş öncesi tekrar doğrula.
