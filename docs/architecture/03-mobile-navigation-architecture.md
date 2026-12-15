# Mobil navigasyon mimarisi

Giriş ekranı oturum doğrulaması ve kullanıcı rolü belirlendikten sonra merkezi yönlendirme callback'ini çağırır. FIELD_PERSONNEL, FieldPersonnelScreen üzerinden AppShell'e ulaşır. COMPANY_ADMIN mevcut SessionVerificationScreen hedefine gider. PDD-012-B ile kendi arıza ve servis atamalarına buradaki ayrı işlem bağlantısından ulaşır. Her iki oturumda mevcut çıkış davranışı korunur. Giriş ekranında navigasyon çubuğu bulunmaz.

AppShell ana ekranları IndexedStack ile saklar ve seçimi AppTab ile yönetir. Sekmeler Ana Sayfa, Görevler, Takvim, Müşteriler ve Ayarlar sırasındadır. Çubuklar Scaffold üzerinden içeriğin dışında yer alır. Görev ön izleme bağlantısı görev ID'sini, özet kartları filtreyi ilgili geçici hedefe taşır. Bildirim ve geçmiş bağlantıları geçici sayfalar açar.

Aktif bakım görevi, Görev Detayı üzerinden Bakım İşlemi route'unu açar. Route ortak AppShell ve Görevler seçimini kullanır. Geri dönüş Görev Detayı'na gider. Sekme seçimi ve bildirim geçişi, kaydedilmemiş değişiklik kararı tamamlanınca ana kabukta yürütülür. [Bakım İşlemi mimarisi](../modules/maintenance/02-maintenance-operation-architecture.md)

Görev Detayı, `ariza` ve `kontrol` türlerini Arıza ve Servis İşlemi route'una yönlendirir. Route, bakım ekranıyla ortak kart ve geçen süre widget'larını kullanır. Görevler sekmesi aktif kalır. [Arıza ve Servis İşlemi](../modules/fault-service/01-fault-service-overview.md)

## Görev alt ekranları

MaintenanceScreen ve FaultServiceScreen aynı AttachmentScreen ve MaterialManagementScreen rotalarını MaterialPageRoute ile açar. AppShell içinde AppTab.tasks etkin kalır. Kayıttan sonra Navigator.pop sonuç olarak dosya listesi veya malzeme özeti ve varsa hedef sekmeyi verir. Ana form tekrar yüklenmez. Alt sekme ve bildirim talepleri ana formun mevcut çıkış kontrolünden de geçer. EntryExitGuard açık kayıt formunun sistem geri tuşunu yönetir.
