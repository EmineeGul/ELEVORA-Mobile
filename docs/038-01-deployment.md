# PDD-038.01 — İnternet üzerinden erişim ve dağıtım

02.01.2027 · Yalnızca dosya incelemesi · Uygulama bekliyor

## Mevcut durum

- Mobil Spring Boot 8082 kullanıyor. backend/application-local.properties içindeki DB_URL ve MOBILE_CRM_BASE_URL yerel makineyi gösteriyor. CRM backend/src/main/resources/application.properties içinde PostgreSQL localhost:5432/crm_system_db, API 8081. CRM Vite geliştirme proxy’si /api isteklerini 127.0.0.1:8081’e iletiyor. Çalışma zamanı değişkenleri farklı olabilir.
- Flutter core/config/app_config.dart içinde debug varsayılanı http://10.0.2.2:8082 yalnızca emülatörden ana bilgisayara gider. Başka ağdan demo için açık bir HTTPS tüneli 8082’ye yönlendirilmeli ve MOBILE_API_BASE_URL kök adresi tanımlanmalı. Windows Store ngrok.yml v3 dosyasında kayıtlı tünel veya endpoint yok. Canlı durum incelenmedi. Tünel DB’yi buluta taşımaz.
- Release ngrok ve IP adreslerini reddediyor. README’de PDD-033.04 açık. PDD-037.07 [kabul kapsamı](modules/037-01-technician-performance.md) tanımlı. Arşiv 037.06’da bitiyor. Backend ve Flutter testlerinde performans kapsamı bulunamadı. Tamamlandığı doğrulanamadı.

## Önerilen hedef

[Mimari](architecture/README.md) ve [bağımsız geliştirme kararı](architecture/02-independent-development-decision.md) korunur. Flutter → HTTPS 443 → mobil Spring Boot 8082 → PostgreSQL 17. CRM ve verileri yerinde kalır. CRM çağrısı gerektiren akışlar varsa buluttaki localhost CRM’ye ulaşamaz. Bu akışlar için ayrıca onaylı özel bağlantı gerekir.

- Demo için [Render Free](https://render.com/docs/free) ve [Neon Free](https://neon.com/pricing) değerlendirilebilir. Önce veri boyutunu ve kotaları kontrol et. Render 15 dakika boşta kalınca uyur. İlk çağrı Flutter’ın 12 saniye sınırını aşabilir.
- Sürekli erişim için düşük maliyetli tek VPS önerilir. Java 17, PostgreSQL 17 ve HTTPS ters proxy aynı sunucuda çalışır. Alan adı, DNS, otomatik sertifika yenileme, güvenlik güncellemeleri, izleme ve sunucu dışı yedek gerekir. DB ve 8082 dış erişime kapalı kalır. Yönetilen DB seçilirse TLS ve erişim kısıtlarını doğrula.

## Onay sonrası geçiş

1. Mobil DB boyutu, roller, eklentiler, Flyway geçmişi ve harici ekleri envantere al. Üretim sırlarını depo dışında tanımla. Test hesaplarını ve erişim izinlerini gözden geçir.
2. [pg_dump](https://www.postgresql.org/docs/17/backup-dump.html) özel format yedeğini ve varsa dosyaları şifreli sakla. İzole boş hedefe pg_restore ile prova yap. Rolleri eşleştir. Uygulamayı başlatmadan önce satır sayılarını, dizileri, ilişkileri, ekleri ve Flyway geçmişini karşılaştır. Bekleyen şema değişikliği varsa dur.
3. Yazmaları durdur. Son yedeği temiz hedefe geri yükle ve kontrolleri tekrarla. Mobil backend bağlantısını hedefe yönlendir. Release için onaylı HTTPS kökünü yol eklemeden MOBILE_PROD_API_BASE_URL ile sağla.
4. Geliştirici bilgisayarı kapalıyken Wi-Fi ve hücresel ağdan giriş, eski kayıt okuma, yetkili yazma ve yeniden girişte kalıcılığı manuel doğrula. Organizasyon izolasyonunu kontrol et. Kabulden sonra genel yazmaları aç.
5. Sorunda hedef yazmalarını durdur. Yeni kayıtları koruyup kaynakla uzlaştırmadan eski DB’ye dönme. Kaynak ve yedekleri kabul tamamlanana kadar koru.
