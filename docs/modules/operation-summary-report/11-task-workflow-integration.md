# Görev tamamlama

Görevi Bitir ve İşlem Özetine Geç ortak raporu açar. Teknik değişiklik varsa önce kaynak form kaydedilir. Eksik rapor saklanabilir. Kaydet ve ön izle görev durumunu değiştirmez.

POST /submit içinde WorkflowServiceImpl atanmış görev satırını kilitler. WorkTimer çalışma aralığını değerlendirir. ReportService.snapshot aynı transaction içinde teknik ve rapor sürümlerini, içeriği ve beyanı doğrular. Teknik form dondurulur, onay kaydı eklenir, süre sabitlenir, görev ve bildirimler güncellenir. Başarısızlıkta işlem geri alınır. İkinci gönderim yeni durumu görür ve reddedilir.

Onay bekleyen ve tamamlanmış görevlerde içerik son gönderimden okunur. İade sonrası /revision/start ile teknik sürüm değişir ve beyan yenilenir. Yönetici kararı, /pause ve /resume mevcut endpointlerde kalır. İmza için yeni bir durum kaydı açılmaz.
