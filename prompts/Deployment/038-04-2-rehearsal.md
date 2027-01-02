Güvenlik incelemesini ve geri alınabilir ROLLBACK provasını onaylıyorum.

- Tablo ve sequence yetkilerini en az yetki ilkesiyle doğrula.
- INSERT, UPDATE, DELETE ve çapraz erişim kontrollerini transaction içinde yap, ROLLBACK uygula. Sequence değişikliklerinin geri alınmadığını dikkate al; izole ortam kullan.
- Eksik CRM portfolio_import tablosunun özgün şemasını bul.
- Mobil V1–V14 şema eşitliğini sütun tipleri, constraint, index, default ve trigger düzeyinde doğrula.
- Flyway baselineVersion=14 uygunluğunu kanıtla.
- Güvenlik incelemesini atlatma.

Kalıcı GRANT, şema değişikliği ve Flyway baseline öncesinde onay iste. Yerel DB ve sentetik verileri koru. Deploy, build, Git ve ücretli işlem yapma. PDD-038.04.2 arşivle. Minimum token kullan.
