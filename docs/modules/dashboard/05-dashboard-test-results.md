# PDD-008 — Test sonuçları

13 Aralık 2026 tarihinde Flutter statik analizi sorun bildirmedi. Flutter testlerinin 31'i geçti. Maven testlerinin 20'si geçti ve atlanan test yoktu. Backend çalıştırması 16 PostgreSQL entegrasyon senaryosu, üç token testi ve bir bootstrap testini içerdi. Test veritabanı, yerel geliştirme veritabanından ayrı geçici PostgreSQL kümesinde çalıştı. Entegrasyon testlerinde CRM adresi ve servis tokenı boştu.

| PDD senaryoları | Kanıt |
| --- | --- |
| 1–4, 25–26 | Flutter giriş ve dashboard testleri, backend 401 kontrolü |
| 5–8, 11–17 | PostgreSQL fixture üzerinde dağılım, ön izleme sırası ve sınırı, rol, kişi ve şirket izolasyonu |
| 9–10 | Flutter model testi ve API boş özet kontrolü |
| 18–24, 27 | Widget testleri, 390 × 844 ve 320 × 640 mantıksal piksel |
| 28 | CRM ayarı kapalı gerçek PostgreSQL entegrasyon testi |
| 29 | PostgreSQL okunmuş/okunmamış ve kiracı kapsamı kontrolü, Flutter rozet testi |
| 30 | Flutter aşağı çekerek yenileme testi |

`mvn package` entegrasyon senaryoları için mevcut `AUTH_TEST_DB_URL`, `AUTH_TEST_DB_USER` ve `AUTH_TEST_DB_PASSWORD` koşullarını kullanır. URL doğrulaması yalnızca yerel `elevora_auth_test` veritabanına izin verir. Testler bu izole veritabanının fixture tablolarını temizler. Flutter komutları `flutter analyze --no-pub` ve `flutter test --no-pub` olarak çalıştırıldı.

## Manuel kabul durumu

Son APK için geliştiricinin Pixel 6a üzerinde yapacağı görsel karşılaştırma ve işlevsel kabul bekliyor. Manuel kapsam saha ve yönetici girişi, son tasarım uyumu, Türkçe metin ve taşma, gerçek görev ve bildirim verileri, kaydırma ve sabit çubuklar, sekmeler ve çıkış, sıfır veri, bağlantı hatası, tekrar deneme, yenileme ve geçersiz oturumu içerir. Emülatör gerektiren otomatik testler çalıştırılmadı. Önceki derlemede gözlemlenen kontroller ve kalan manuel adımlar [görsel doğrulama belgesinde](06-dashboard-visual-verification.md) yer alır.
