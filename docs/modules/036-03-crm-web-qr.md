# PDD-036.03 – CRM Web QR Kod

CRM frontend içinde ElevatorDetailPage.jsx, ElevatorQr.jsx ve elevator-qr.css aktif müşteri ve asansör için GET `/api/asansorler/{id}/qr` yanıtını kullanır. Yönetici ve organizasyon denetimi PDD-036.02 sunucusundadır. 403 yanıtında bölüm gizlenir. Yükleme, hata ve tekrar deneme durumları vardır. PNG indirme özgün QR görselini verir. Baskı etiketi logo, QR ve asansör kodunu içerir.

CRM docs/ASANSOR_FOTOGRAFLARI.md manuel SQL sürecini belgeler. backend/pom.xml içinde Flyway yoktur ve application.properties içinde Hibernate ddl-auto=validate ayarlıdır. V37 otomatik uygulanmaz. Yeni bağımlılık eklenmedi.

Yalnız statik inceleme yapıldı. V37 uygulanmış ortamda yönetici erişimi, farklı organizasyon, dar ekran, PNG indirme ve baskı önizlemesi manuel doğrulama bekliyor.
