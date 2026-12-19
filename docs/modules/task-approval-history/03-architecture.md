# Katmanlar ve yükleme davranışı

Flutter tarafında TaskListScreen ile AdminFieldOperationsScreen, ApprovalHistoryScreen açar. ApprovalHistoryProvider arama, durum, filtre, sıralama, yükleme ve işlem hatalarını yönetir. MobileApprovals, MobileAuthRepository.authorized ile oturumu kullanır. ApprovalHistoryApi, ApiClient üzerinden JSON ve PDF alır. Kaydetme işlemini file_picker yürütür.

Spring tarafında ApprovalHistoryController isteği HistoryQuery ve sayfa parametreleriyle alır. ApprovalHistoryServiceImpl rolü, kapsamı, tarih sınırlarını ve gönderimi doğrular. ApprovalHistoryRepository parametreli PostgreSQL sorgularını yürütür. ApprovalPage liste, sayfa ve istatistikleri taşır. ReportPdf her istek için ayrı PDFBox belgesi oluşturur.

Liste sorgusu son kişisel gönderimi görev başına tek satırla birleştirir. Filtrelenmiş küme üzerinden sayaçlar, durum filtresi sonrası sonuç sayısı ve sayfa alınır. Kart başına yeni sorgu yapılmaz. Değerlendirme ve zaman çizelgesi açılışta ayrı yüklenir. İstekler salt okunur, REPEATABLE_READ transaction kullanır.

350 ms arama gecikmesi uygulanır. Eski istek yanıtları yeni sonucu ezemez. Liste değişikliği algılanırsa sayfalama ilk sayfadan başlar. Gerçek saha hacminde performans ölçümü yapılmadı.
