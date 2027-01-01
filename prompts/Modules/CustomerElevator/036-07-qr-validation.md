CRM: `C:\crm Bitirme\CRM`\
Mobil: `C:\MOBİL\ELEVORA Mobile`



PDD-036.01–036.06 toplu doğrulamasını gerçekleştir.

- V37 SQL migration'ı izole PostgreSQL üzerinde doğrula. Ana DB'ye uygulamadan önce onay iste.
- ZXing ve mobile_scanner bağımlılıklarını çözümle.
- CRM ve mobil backend derleme/test, CRM frontend build, Flutter analyze/test ve debug APK doğrulamalarını yap.
- QR üretme, PNG indirme, yazdırma, çözümleme, dijital kimlik, bakım geçmişi ve görev eşleştirmeyi doğrula.
- Organizasyon izolasyonu, yetkisiz erişim, geçersiz QR ve mükerrer tarama senaryolarını test et.
- Gerçek CRM–Mobil entegrasyonunu doğrula. Fiziksel cihaz yoksa manuel kamera testini BLOCKED bırak.
- Tespit edilen hataları minimum kapsamda düzelt.
- Fiziksel QR etiket değiştirme sınırlılığını belgele.

PDD-036.07 arşivle, indeksleri güncelle. Geçici süreçleri kapat. Git işlemi yapma. Minimum token kullan. Gerçek sonuçları PASS/PARTIAL/BLOCKED olarak bildir.
