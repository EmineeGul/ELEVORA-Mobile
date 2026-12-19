# İş akışı entegrasyonu

Görevlerim → Onay ve İşlem Geçmişi → Düzeltme İstenen → Yönetici Düzeltme Talebi → Düzeltmeleri Yap → Revizyonu Başlat.

Kullanıcı onay verince MobileApprovals mevcut POST /api/tasks/{id}/revision/start işlemini çağırır. WorkflowServiceImpl görevi kilitler, yetkiyi, son yerel iade kararını ve form durumunu kontrol eder. Yeni revizyon başlangıcında birikmiş süre korunur. Başlamış revizyona dönüş yalnızca görevi tekrar okur. Duraklatılmış görevde devam işlemi mevcut görev detayında yapılır.

Bakım, arıza ve kontrol ekranları aynı teknik formları kullanır. Malzeme ve ekler bu akıştan düzenlenir. Görevi Bitir rapor ve teslim koşullarını uygular. Nihai POST /submit yeni gönderim oluşturur. Gönderene ait değerlendirme geçmişi korunur.

Yönetici kararı için mevcut yetkili işlem geçerlidir. Teknisyen ekranında yönetim çağrısı yoktur. Kişisel ONAY_SONUCU veya DUZELTME bildirimi son gönderimle ilişkili ve okunmamışsa Yeni etiketi gösterilir. Açıklama ilgili değerlendirmede yer alır. Rapor görünümünden dönünce liste yenilenir. Teknisyen aşağı çekerek de yenileyebilir.
