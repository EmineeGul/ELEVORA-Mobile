# Kullanıcı rolleri ve izinleri

Şirket yöneticisi mevcut şirket hesabını kullanır. CRM'deki mevcut rol adı `yonetici` değeridir. Saha personeli, yöneticinin kendisi için tanımladığı mobil hesapla giriş yapar. Erişim, backend tarafından rol, organizasyon ve gerektiğinde atama bilgisine göre sınırlandırılır ([iş kuralları](05-business-rules.md)).

| İşlem | Şirket yöneticisi | Saha personeli |
|---|---|---|
| Ana sayfa | Kendi şirketindeki görev, bakım, arıza ve onay özetleri | Kendi görev özeti |
| Personel | Kendi şirketindeki personeli görüntüler ve saha işlemlerini takip eder | Kendi profilini yönetir |
| Görev oluşturma ve atama | Kendi şirketinde görev oluşturur ve kendisine veya uygun personele atar | İzin verilmez |
| Görev yürütme | Şirket görevlerini izler. Kendi atamasında görevi başlatır, kontrol listesi, not ve dosya ekler | Kendi görevlerini başlatır, kontrol listesi, not ve dosya ekler, tamamlanan kendi görevlerini görüntüler |
| Görev onayı | Bekleyen görevleri inceler, onaylar veya düzeltmeye gönderir | Kendi görevini onaya gönderir, iade edilen görevi düzeltir ve yeniden gönderir |
| Bakım ve arıza | Şirket işlemlerini izler. Kendi atamalarını yürütür, malzemeleri ve müdahaleyi kaydeder | Kendi atamalarını yürütür, bakım malzemelerini ve arıza müdahalesini kaydeder |
| Fotoğraf ve imza | Yetkili şirket kayıtlarını görüntüler. Kendi atamalarına fotoğraf ve müşteri imzası ekler | Atandığı operasyonlara kamera veya galeri fotoğrafı ekler ve müşteri imzası alır |
| Müşteri ve asansör | Şirketinin müşterilerini ve ilgili asansörleri görüntüler | Atandığı operasyonla ilişkili bilgileri görüntüler |
| Bildirim | Şirketindeki onay bekleyen işlemler | Kendi atama, onay ve düzeltme olayları |
| Profil | Kendi profilini görüntüler, izinli alanları ve parolasını günceller | Aynı işlemleri kendi hesabında yapar |

Yöneticinin mobilde personel hesabı oluşturma, silme ve mobil erişim ayarlarını değiştirme yetkileri henüz kararlaştırılmamıştır.

PDD-005 ile `COMPANY_ADMIN` saha yetkisi de alır. Kendi tamamladığı işi onaylama kuralı açık karardır. [Mobil rol ve yetki matrisi](modules/authentication/04-role-permission-matrix.md)

## PDD-013 ve PDD-014

Aktif oturumun organizasyonu ve görev ataması zorunludur. FIELD_PERSONNEL bakım, arıza ve servis kapsamında çalışır. COMPANY_ADMIN kendi arıza ve servis görevlerinde yetkilidir. Bakım, şirket geneli listeleme, katalog düzenleme ve stok hareketi yetkisi eklenmedi. Okuma ve içerik aynı kapsamda denetlenir. Yazmada görev kilidi ve formun düzenlenebilirliği kontrol edilir.
