# Kullanıcı rolleri ve izinleri

Şirket yöneticisi mevcut şirket hesabını kullanır. CRM'deki mevcut rol adı `yonetici` değeridir. Saha personeli, yöneticinin kendisi için tanımladığı mobil hesapla giriş yapar. Erişim, backend tarafından rol, organizasyon ve gerektiğinde atama bilgisine göre sınırlandırılır ([iş kuralları](05-business-rules.md)).

| İşlem | Şirket yöneticisi | Saha personeli |
|---|---|---|
| Ana sayfa | Kendi şirketindeki görev, bakım, arıza ve onay özetleri | Kendi görev özeti |
| Personel | Kendi şirketindeki personeli görüntüler ve saha işlemlerini takip eder | Kendi profilini yönetir |
| Görev oluşturma ve atama | Kendi şirketinde görev oluşturur ve uygun personele atar | İzin verilmez |
| Görev yürütme | Şirket görevlerini, detaylarını ve geçmişini izler | Kendi görevlerini başlatır, kontrol listesi, not ve dosya ekler, tamamlanan kendi görevlerini görüntüler |
| Görev onayı | Bekleyen görevleri inceler, onaylar veya düzeltmeye gönderir | Kendi görevini onaya gönderir, iade edilen görevi düzeltir ve yeniden gönderir |
| Bakım ve arıza | Şirket kayıtlarını ve saha işlemlerini görüntüler | Kendi atamalarını yürütür, bakım malzemelerini ve arıza müdahalesini kaydeder |
| Fotoğraf ve imza | Kendi şirketindeki yetkili kayıtların fotoğraf ve imzalarını görüntüler | Atandığı operasyonlara kamera veya galeri fotoğrafı ekler ve müşteri imzası alır |
| Müşteri ve asansör | Şirketinin müşterilerini ve ilgili asansörleri görüntüler | Atandığı operasyonla ilişkili bilgileri görüntüler |
| Bildirim | Şirketindeki onay bekleyen işlemler | Kendi atama, onay ve düzeltme olayları |
| Profil | Kendi profilini görüntüler, izinli alanları ve parolasını günceller | Aynı işlemleri kendi hesabında yapar |

Yöneticinin mobilde personel hesabı oluşturma, silme ve mobil erişim ayarlarını değiştirme yetkileri henüz kararlaştırılmamıştır.
