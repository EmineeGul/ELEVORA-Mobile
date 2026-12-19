# Mobil navigasyon mimarisi

## PDD-020 kişisel onay geçmişi

TaskListScreen arama alanı üzerinde HistoryLink gösterir. Yönetici kendi AdminFieldOperationsScreen listesinden erişir. ApprovalHistoryScreen aynı AppShell ve Görevler sekmesini kullanır. Geri oku kaynak listeye döner. Görev kimliği mevcut görev detayına, onaylanmış revizyon sonucu mevcut teknik forma yönlendirir. Geçmiş rapor ReportSections ile salt okunur açılır. PDF için yalnız sistem dosya seçicisi açılır. [İş akışı](../modules/task-approval-history/11-workflow-integration.md)

## PDD-019 teslim aşaması

Görevi Bitir hazır raporda OperationSummaryScreen üzerinden DeliveryScreen açar. AppShell içinde Görevler seçili kalır. Raporu Görüntüle salt okunur ön izleme açar. Düzenle rapora döner ve veriyi yeniler. Geri, bildirim ve sekme geçişleri kaydedilmemiş formu kontrol eder. Başarıda submitted sonucu üst ekrana döner. [Akış](../modules/customer-signature-delivery/11-workflow-integration.md)

Giriş ekranı oturum doğrulaması ve kullanıcı rolü belirlendikten sonra merkezi yönlendirme callback'ini çağırır. FIELD_PERSONNEL, FieldPersonnelScreen üzerinden AppShell'e ulaşır. COMPANY_ADMIN mevcut SessionVerificationScreen hedefine gider. PDD-012-B ile kendi arıza ve servis atamalarına buradaki ayrı işlem bağlantısından ulaşır. Her iki oturumda mevcut çıkış davranışı korunur. Giriş ekranında navigasyon çubuğu bulunmaz.

AppShell ana ekranları IndexedStack ile saklar ve seçimi AppTab ile yönetir. Sekmeler Ana Sayfa, Görevler, Takvim, Müşteriler ve Ayarlar sırasındadır. Çubuklar Scaffold üzerinden içeriğin dışında yer alır. Görev ön izleme bağlantısı görev ID'sini, özet kartları filtreyi ilgili geçici hedefe taşır. Bildirim ve geçmiş bağlantıları geçici sayfalar açar.

Aktif bakım görevi, Görev Detayı üzerinden Bakım İşlemi route'unu açar. Route ortak AppShell ve Görevler seçimini kullanır. Geri dönüş Görev Detayı'na gider. Sekme seçimi ve bildirim geçişi, kaydedilmemiş değişiklik kararı tamamlanınca ana kabukta yürütülür. [Bakım İşlemi mimarisi](../modules/maintenance/02-maintenance-operation-architecture.md)

Görev Detayı, `ariza` ve `kontrol` türlerini Arıza ve Servis İşlemi route'una yönlendirir. Route, bakım ekranıyla ortak kart ve geçen süre widget'larını kullanır. Görevler sekmesi aktif kalır. [Arıza ve Servis İşlemi](../modules/fault-service/01-fault-service-overview.md)

## Görev alt ekranları

MaintenanceScreen ve FaultServiceScreen aynı AttachmentScreen ve MaterialManagementScreen rotalarını MaterialPageRoute ile açar. AppShell içinde AppTab.tasks etkin kalır. Kayıttan sonra Navigator.pop sonuç olarak dosya listesi veya malzeme özeti ve varsa hedef sekmeyi verir. Ana form tekrar yüklenmez. Alt sekme ve bildirim talepleri ana formun mevcut çıkış kontrolünden de geçer. EntryExitGuard açık kayıt formunun sistem geri tuşunu yönetir.
