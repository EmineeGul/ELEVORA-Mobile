# Uygulama

main.dart tr_TR ile Material, Widgets ve Cupertino delegelerini yükler. Tarih, saat ve ondalık virgül iş kuralları korundu. TaskListProvider kırpılmış sorguyu TaskApi üzerinden URI parametresiyle gönderir. ApiClient JSON ve AttachmentApi çok parçalı istek metinleri için UTF-8 kullanır.

TaskRepository.normalize iki tarafta NFC, noktalı küçük i düzeltmesi, translate ve C karşılaştırmasıyla lower uygular. strpos kısmi eşleşir. Organizasyon, kişi, rol ve bağlı parametreler korunur. Yönetici görevleri aynı sorguyu kullanır.

turkishSearchKey birleşik ve ayrıştırılmış Türkçe harfleri eşler. AttachmentProvider, MaterialManagementProvider ve malzeme seçicisi bu işlevi kullanır. Görev detayı, bakım ve arıza formlarındaki serbest girişler korunur.
