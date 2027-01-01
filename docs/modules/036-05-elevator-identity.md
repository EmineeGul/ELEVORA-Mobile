# PDD-036.05 – Asansör dijital kimliği · PARTIAL

Her iki QR girişinde doğrulama sonrası tek cihaz açılır. Müşteri ve görev detayları mevcut ekranları kullanır. Bağlantı hatasında aynı kod yeniden denenebilir.

POST `/api/elevators/resolve-qr` yanıtına CRM cihaz ve müşteri alanları, activeTasks ve maintenanceHistory eklendi. Önce CRM, ardından mobil backend ve Flutter güncellenmelidir. CRM’de ayrı bina/blok alanı bulunmadığından kayıt yok gösterilir.

Görev numarası organizasyon içinde benzersizdir. CRM atamaları mobil görevlerle cihaz ve müşteri kapsamında kesiştirilir. Son bakım tamamlanma tarihinden, sonraki bakım gelecekteki ilk planlı görevden gelir. Açık arızalar teknisyenin aktif arıza görevleridir. Tarihler ve görev durumları mobil CRM eşitlemesine bağlıdır.

Test ve build yapılmadı. İki giriş, çoklu cihaz, görev geçişi, eksik alan, ağ kesintisi, rol değişimi, başka organizasyon ve geri alınan atama manuel doğrulama bekliyor.
