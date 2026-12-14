# Bakım İşlemi API sözleşmesi

Tüm yollar `/api/tasks/{taskId}/maintenance` tabanına bağlıdır. Mevcut JWT erişim akışı kullanılır. Yanıtlar önbelleğe alınmaz.

| HTTP | Yol eki | Davranış |
| --- | --- | --- |
| POST | / | Yetkili aktif bakım görevi için formu açar veya ilk formu oluşturur. |
| GET | / | Var olan formu ve ekran verisini getirir. |
| PUT | /draft | Taslağın güncel sürümünü atomik olarak kaydeder. |
| GET | /readiness | Kalıcı taslağı doğrular, eksikler ve izin verilen değerlendirmeleri döndürür. |

Bakım yanıtı görev özetini, mutlak başlangıç anını, düzenlenebilirliği, taslağı, son kayıt anını, liste kategorilerini ve maddelerini, ilerleme sayılarını, uygunsuzluk özetini, fotoğraf ve malzeme özetlerini içerir.

Taslak isteği `version`, `answers`, `operations`, `otherOperations`, `notes`, `assessment`, `followUp`, `followUpNotes`, `followUpPriority` ve `followUpDate` alanlarını kabul eder. Cevap, `itemId` ve `result` ile başlar. Uygunsuzlukta açıklama, seviye, müdahale durumu, güvenli kullanıma etki, giderilme açıklaması ve yeniden kontrol teyidi bulunabilir. Tarih `YYYY-MM-DD` biçimindedir. Yeni sürüm başarılı kayıtta döner.

| Kod | Örnek |
| --- | --- |
| 400 | Geçersiz enum, yinelenen veya görev dışında kalan madde, izinsiz Uygulanamaz |
| 401 veya 403 | Geçersiz oturum veya uygun olmayan rol |
| 404 | Görev kapsamı dışında, bakım dışı görev veya bulunmayan form |
| 409 | Eski taslak sürümü veya düzenlemeye kapalı durum |
| 422 | Güvenlik değerlendirmesiyle çelişen giriş veya açık bulguyu geçersiz biçimde değiştirme |

Hazır olma sonucu `errors` ve `allowedAssessments` listeleridir. Boş `errors` listesi kayıtlı taslağın sonraki aşama için hazır olduğunu belirtir.
