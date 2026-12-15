# Malzeme API sözleşmesi

JWT ile /api/tasks/{task}/materials kullanılır. GET katalog, düzenleme izni, kontrol maddeleri, aktif fotoğraflar, kullanım durumu, sürüm, son kayıt zamanı ve rows listesini döndürür. Satırda kind, id, catalogId, name, unit, quantity, description ve created bulunur. PART için part, NEED için priority ve reason eklenir.

PUT her onayda tek MaterialCommand alır ve başarılıysa 200 ile güncel GET görünümünü döndürür. Ortak alanlar requestId (UUID), version ve kind. Düzenleme id ile, mantıksal silme id, catalogId ve remove=true ile yapılır.

| kind | Girdi ve etki |
|---|---|
| STATUS | used boolean. Kullanım durumunu kaydeder. |
| USE | catalogId, quantity, unit, isteğe bağlı description, itemId ve serials. |
| PART | USE alanları ile oldName, oldBrand, oldModel, oldSerial veya unreadable, condition, disposition, other, reason, oldPhoto ve newPhoto. |
| NEED | catalogId, quantity, unit, priority, reason, description. Ayrı ihtiyaç kaydı. |

400 geçersiz miktar, birim, katalog veya ilişki. 401 oturum, 403 rol, 404 görev ya da kayıt kapsamı, 409 sürüm, durum veya seri çakışması. Hata gövdesi status ve code içerir. Aynı istek aynı görevde tekrarlandığında ikinci kayıt oluşmaz. Görev kilidi, kullanım, seri, bağlantı, sürüm ve geçmiş aynı transaction içindedir.
