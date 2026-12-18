# Katmanlar ve bağımlılıklar

OperationSummaryScreen, ReportSteps ve ReportSections ortak AppShell, TaskDetailSummary, TaskElapsedTime ve AttachmentViewer bileşenlerini kullanır. ReportProvider ekran durumunu yönetir. ReportRepository arayüzünü MobileTaskDetailRepository uygular. TaskApi mevcut oturum ve ağ katmanını kullanır.

ReportController → ReportService → ReportServiceImpl → ReportRepository. Teknik servisler mevcut erişim ve uygunluk kararlarını sağlar. AttachmentRepository ve MaterialRepository görev kapsamındaki satırları verir. Aktif rapor REPEATABLE_READ ile tutarlı okunur.

PDD-008–010 navigasyon ve görevi, PDD-011 bakımı, PDD-012 ve 012-B servis ve yönetici erişimini, PDD-013 kanıtları, PDD-014 malzemeleri, PDD-015 regresyon kapsamını, PDD-016 Türkçe metni, PDD-017 ve R01 sayaç ve gönderimi sağlar.
