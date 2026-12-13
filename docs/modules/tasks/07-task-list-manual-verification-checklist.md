# PDD-009 — Manuel doğrulama

Durum bekliyor. Geliştirici bu kontrolleri cihazda veya emülatörde uygular.

| Ön koşul | İşlem | Beklenen sonuç |
| --- | --- | --- |
| Mobil backend açık, saha hesabı ve görev kayıtları var | Giriş yap, Ana Sayfa ve Görevler sekmelerini aç | Doğru rol, gerçek atamalar, gerçek bildirim sayısı ve ortak çubuklar görünür |
| Temsilî kayıtlar ve Stitch referansı var | Dar ve geniş ekranda kartları karşılaştır, listenin sonuna kaydır | Metin okunur, kartlar taşmaz, çubuklar sabit kalır ve son kart görünür |
| Farklı görev, müşteri ve asansör referansları var | Numara, Türkçe metin, müşteri ve asansör referansı ara, sonra aramayı sil | Sorgu yetkili görevlerin tümüne uygulanır ve temizlenince liste yenilenir |
| Çeşitli durumlar var | Hızlı filtreleri yatay kaydır ve sırayla seç | Sonuç ve sayaçlar doğru, gerçek durumlar kartlarda ayrı |
| Çeşitli tür ve öncelikler var | Paneli aç, taslak değişiklikle kapat, sonra filtreleri uygula ve temizle | İlk kapanış sorguyu korur. Uygulama ve temizleme ilk sayfayı yükler. |
| Planlanan tarihleri farklı görevler var | Bugün, hafta, ay ve özel aralığı dene. Ters tarih gir. | Şirket zamanına göre kayıtlar döner. Ters tarih engellenir. |
| Yetkili ve başka personele ait müşteri referansları var | Müşteri seçicide numara ara | Sadece yetkili referanslar görünür |
| Kritik, yüksek ve tarihsiz görevler var | Öncelik ve planlanan tarih arasında geçiş yap | Aktif kritik ilk sırada. Tarihsizler ilgili grubun sonunda. |
| Son tarihi geçmiş aktif ve onay bekleyen görevler var | Kartları karşılaştır | Gecikti etiketi yalnızca bitişi olmayan uygun aktif görevde görünür |
| Devam eden bakım ve geçerli cevaplar var | Kontrol listesi alanını incele | Gerçek madde oranı yüzde ve çubukta görünür |
| Onay, düzeltme ve tamamlanma kayıtları var | İlgili kartları aç | Gerçek durum, varsa bitiş ve onay bilgisi görünür. Geçici detay açılır. |
| Bugüne ve farklı tarihlere ait görevler var | Ana sayfa kartlarını ve Tümünü Gör bağlantılarını aç | Görevler sekmesi etkinleşir. Filtre özeti ve toplam ana sayfa grubuyla uyumludur. |
| En az 21 görev ve etkin filtre var | Sona kaydır, başka sekmeye geçip dön, aşağı çekerek yenile | Sonraki sayfa eklenir. Sekme değişiminde filtre ve kaydırma, yenilemede sorgu korunur. |
| Eşleşmeyen filtre veya görevsiz hesap var | İlgili listeyi aç | Uygun boş durum ve gerektiğinde temizleme işlemi görünür |
| Mobil backend bağlantısı kesilebilir | İlk ve sonraki sayfada bağlantıyı kes, geri aç ve tekrar dene | Hata görünür, sonraki sayfa hatasında ilk kayıtlar korunur, tekrar deneme çalışır |
| Saha ve yönetici test hesapları var | Saha hesabından çık ve yöneticiyle giriş yap | Önceki görev verisi temizlenir. Yönetici mevcut doğrulama ekranına gider. |
