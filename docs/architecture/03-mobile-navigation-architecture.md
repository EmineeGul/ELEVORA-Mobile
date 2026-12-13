# Mobil navigasyon mimarisi

Giriş ekranı oturum doğrulaması ve kullanıcı rolü belirlendikten sonra merkezi yönlendirme callback'ini çağırır. FIELD_PERSONNEL, FieldPersonnelScreen üzerinden AppShell'e ulaşır. COMPANY_ADMIN mevcut SessionVerificationScreen hedefine gider. Her iki oturumda mevcut çıkış davranışı korunur. Giriş ekranında navigasyon çubuğu bulunmaz.

AppShell ana ekranları IndexedStack ile saklar ve seçimi AppTab ile yönetir. Sekmeler Ana Sayfa, Görevler, Takvim, Müşteriler ve Ayarlar sırasındadır. Çubuklar Scaffold üzerinden içeriğin dışında yer alır. Görev ön izleme bağlantısı görev ID'sini, özet kartları filtreyi ilgili geçici hedefe taşır. Bildirim ve geçmiş bağlantıları geçici sayfalar açar.
