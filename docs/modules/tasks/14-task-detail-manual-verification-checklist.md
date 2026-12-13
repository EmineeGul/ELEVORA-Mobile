# PDD-010 — Manuel doğrulama

Durum bekliyor. Aşağıdaki kontroller geliştirici tarafından cihazda veya emülatörde yapılır.

| Ön koşul | İşlem | Beklenen sonuç |
| --- | --- | --- |
| Yerel backend ve saha hesabı | Tam kapatıp aç, giriş yap | Giriş ekranı açılır, geçerli e-posta ve parola sonrası ana sayfa gelir |
| Ana sayfada ve filtreli listede atanmış görev var | Her iki ekrandan ayrı ayrı bir kart aç ve geri dön | Gerçek görev açılır, Görevler sekmesi seçili görünür, geri dönüş doğru kaynağa gider |
| Görevde başlık, öncelik, durum, planlama ve açıklama var | Detayı kaydır | Gerçek veriler okunabilir, AppBar ve alt çubuk sabit, en son kart erişilebilir |
| Devam eden bakım ve cevaplanmış kontrol maddeleri var | Kart ve detay ilerlemesini karşılaştır | Aynı tamamlanmış/toplam oranı ve yüzde görünür |
| İade edilen görev ve gerçek iade kaydı var | Detayı aç | İade nedeni uyarı alanında görünür |
| Müşteri/asansör referansları ve eksik iletişim/konum var | Bilgi kartlarını aç | Gerçek referanslar ve eksik veri bildirimi, geliştirme aşamasındaki hedefler |
| Personelin gerçek saha fotoğrafı ve çok sayfalı geçmişi var | Fotoğraf ve geçmiş bölümlerine git | Ad/tür/boyut görünür. Geçmiş en yeni önce yüklenir ve devamı istenebilir. |
| Başlatılabilir görev var | Görevi Başlat'a bas, Vazgeç'i seç ve tekrar başlat | Vazgeç durum değiştirmez. Onayda gerçek başlangıç, yeni durum ve tek geçmiş kaydı görünür. |
| Başlatma tamamlandı | Ana sayfa ve filtreli listeye dön | Sayaçlar güncel, görevin eski filtreye uymayan satırı kaldırılmış, sorgu tercihleri korunmuş |
| Başlamış, onay bekleyen, tamamlanmış ve iptal edilmiş görevler var | Her görevde işlem alanını incele | Uygun işlem/okuma hedefi görünür. İptal görevde işlem alanı yoktur. |
| Görev açıkken bağlantı kesilebilir | Yenile, yeniden bağlan ve tekrar dene | Anlaşılır hata ve yeniden yükleme sunulur |
| Detay açık | Diğer sekmeye geç ve oturumu kapat | Önceki görev detayı taşınmaz, giriş ekranı açılır |
