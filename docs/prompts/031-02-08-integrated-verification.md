# PDD-031.2.8 – Bütünleşik Doğrulama ve Kapanış

Proje dizinleri:

- CRM: `C:\crm Bitirme\CRM`
- Mobil: `C:\MOBİL\ELEVORA Mobile`

PDD-031.2.1–031.2.7 geliştirmelerini bütünleşik olarak doğrula.

1. CRM V32, V33 ve V34 migration dosyalarının sıralamasını, şema uyumluluğunu ve mevcut kayıtların korunmasını kontrol et. Migrationları yalnızca izole test veritabanında doğrula.
2. CRM backend ve mobil backend compile, CRM frontend build ve Flutter analyze çalıştır.
3. İlgili testlerle görev atama, düzenleme, iptal, yeniden atama, onay ve revizyon akışlarını doğrula.
4. Bağlantı kesintisi, otomatik retry, altı deneme sınırı, manuel retry, yeniden başlatma, mükerrer olay, olay sıralaması ve organizasyon izolasyonunu doğrula.
5. CRM Mobil Aktarımlar bölümünün gerçek API verileriyle uyumunu kontrol et.
6. Yalnızca bu kapsamda tespit edilen hataları minimum değişiklikle düzelt.

**Kurallar:**

- Ana veritabanına müdahale etme.
- Mevcut çalışan süreçlere dokunma.
- Geçici test süreçlerini ve test verilerini işlem sonunda temizle.
- Git commit ve push yapma.
- Promptu ve doğrulama raporunu arşivle, README indeksini güncelle.
- Her kontrolü PASS, FAIL, PARTIAL veya NOT TESTED olarak raporla.
- Doğrulanmayan işlemleri tamamlanmış kabul etme.
- Sonraki PDD aşamasına geçme.
- Minimum token harca, gereksiz dosya taraması yapma.
- Sonucu en fazla 8 maddede bildir.
