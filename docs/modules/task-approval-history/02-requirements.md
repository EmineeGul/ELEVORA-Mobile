# Gereksinim izlenebilirliği

Bölümler [PDD-020](../../prompts/020-task-approval-status-and-operation-history.md) içindeki numaraları izler. B ve F numaraları [test matrisindeki](08-test-results.md) backend ve Flutter senaryolarıdır.

| Bölümler | Kod | API ve kayıt | Kontrol |
| --- | --- | --- | --- |
| 1–4 | ApprovalHistoryScreen, ApprovalHistoryServiceImpl | history, gorevler | B1–7, F1 |
| 5–8, 32, 35, 42 | HistoryLink, AppShell, ElevoraAppBar | history.unread, bildirimler | F1, F26–28, cihaz kabulü |
| 9–10, 12 | ApprovalHistoryRepository.list, ApprovalHistoryProvider.select | history, statistics, onay_islemleri | B4–10, F2–4, F7 |
| 11, 13–14 | TaskSearch, HistoryQuery, TaskRepository.normalize, _Filters | history ve options, gorevler, servis_raporlari | B11–18, F5–11 |
| 15–21 | _HistoryCard, ReportProgress, WorkflowServiceImpl | revision/start, submit, onay_islemleri, musteri_imzalari | B19–31, F12–19 |
| 22–24 | _HistorySection, timeline, reviews | history?timeline=true, approval-history, gorev_islem_gecmisi | B19–22, F16–17 |
| 25–29 | archivedReport, ReportSections, ReportPdf, ApiClient | reports/{submission}, pdf, gonderim_icerigi | B23–24, B32–36, F20, F22 |
| 30–31 | signatureLabels, RefreshIndicator | teslim kaydı ve bildirimler | B29–31, F21, F25 |
| 33–34 | ApprovalHistoryProvider ve bölüm durumları | Liste ve detay çağrıları | F17, F19, F22–24 |
| 36–40 | TenantContext, ApprovalHistoryRepository | Organizasyon, güncel atama ve gönderen koşulları | B1–3, B25–28, B33 |
| 41–45 | Flutter katmanları ve testleri | Tam test paketleri | B1–38, F1–28 |
| 46–51 | Modül belgeleri, PDD-020-A ve sonuç raporu | V10 değişmedi | Cihaz kabulü bekliyor |

Bağımsız veritabanında müşteri, bina ve asansör adları bulunmadığında görevdeki gerçek kimlikler kullanılır. Yapılandırılmış düzeltme bölümleri, geçmişte kaydedilmemiş olaylar ve eksik rapor kopyaları türetilmez.
