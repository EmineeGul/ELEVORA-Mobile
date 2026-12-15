# PDD-014 geliştirme öncesi teknik karar raporu

[Onaylar](../../prompts/014-A-decisions.md) kapsamında V6 sonrasında V7 kullanılacak. Yeni bağımlılık yok.

| Konu | Mevcut durum, seçenek ve karar | Risk ve kontrol |
|---|---|---|
| 1–4 | Mevcut kullanım satırında ad, birim ve miktar var. Katalog ve tekil değişim ilişkisi eklenir. Ayrı miktar tutmak çift sayıma yol açar. | Tek transaction ve tek kullanım. Eski satırlar korunur. |
| 5–7 | Seri geçmişi yok. Ömür boyu benzersizlik yeniden takmayı engeller. Aktif organizasyon, katalog ve seri benzersiz olur. Her fiziksel parça ayrı satırdır. | Söküm geçmişi saklanır. NUMERIC(12,3), pozitif, en çok 999999999.999 ve bölünemez birimde tam sayı. |
| 8–10 | Otomatik birleştirme amaç kaybettirir. Tekrar seçimi uyarılır. Hayır aktif kullanımla çelişemez. | Değişim kaldırılınca yalnız bağlı kullanım da mantıksal silinir. Fotoğraf korunur. |
| 11–12 | Ayrı ihtiyaç satırları birden çok talebi destekler. Güvenilir stok bulunmuyor. | Stok gösterilmez, kullanım stok gerekçesiyle engellenmez ve hareket üretmez. |
| 13–15 | Toplu kayıt yerine onay başına kayıt. Görev sürümü ve istek UUID ile çakışma kontrolü. | Eski/yeni fotoğraflar V6 aktif görev fotoğraflarıyla sınırlıdır. |
| 16–20 | Mevcut form okuma ve düzenleme yetkisi korunur. GET ve PUT /api/tasks/{task}/materials ile tek görev görünümü ve atomik komut. | Yeni rol, stok işlemi veya tamamlanma koşulu yok. İzole Flyway ve eşzamanlılık testi yerel uygulamadan önce gelir. |
