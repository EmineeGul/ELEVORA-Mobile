# Tasarım ve güvenlik

[PDD-013-A](../../prompts/013-A-decisions.md) uygulanır. Ayrı Stitch görseli bulunmadı. AppShell ve mevcut tema kullanıldı. Müşteri ve asansör numaraları gösterilir.

image_picker 1.2.4 ve file_picker 13.6.3 sistem seçicilerine erişir. PDFBox 3.0.5 sayfaları render eder. Özel depoda orijinal korunur. Önizleme ayrı PNG olarak üretilir. EXIF/GPS çıkarılmaz. Zararlı yazılım taraması yoktur.

AttachmentStorage değiştirilebilir. Başarısız transaction yeni içeriği geri alır. Saatlik AttachmentCleanup 30 gün dolunca yalnız yeni UUID anahtarlarını temizler. Uygulama süreci sonlandırıldığında bekleyen seçimler kurtarılmaz.
