# PDD-008 — Ana sayfa API sözleşmesi

`GET /api/dashboard/summary` Bearer erişim tokenı ve FIELD_PERSONNEL rolü gerektirir. İstek parametresi tanımlı değildir. Başarılı yanıt HTTP 200 ve `Cache-Control: no-store` döndürür. Oturumsuz erişim 401, şirket yöneticisi erişimi 403 döndürür.

| Alan | Sözleşme |
| --- | --- |
| date | Şirketin saat dilimindeki gün, ISO tarih |
| total, pending, inProgress, completed | Bugünün iptal edilmemiş görev sayıları |
| unread | Bu kullanıcı ve şirkete ait okunmamış bildirimlerin sayısı |
| urgentCount, urgent | Açık Yüksek/Kritik görev sayısı ve en fazla 10 ön izleme, Kritik önce |
| today | Planlanan başlangıç ve ID sırasıyla en fazla üç görev |
| maintenance | Şu andan sonraki açık bakım görevlerinden aynı sırayla en fazla 10 ön izleme |

Görev nesnesinde `id`, `number`, `title`, `type`, `status` ve `priority` her zaman bulunur. `customerId`, `elevatorId`, `scheduled` ve `description` null olabilir. Planlanan zaman şirket saat dilimine çevrilmiş ISO yerel tarih ve saattir. Acil kart açıklaması en fazla 500 karakterdir.

Gün sınırları şirketin `zaman_dilimi` değerine göre gece yarısından bir sonraki gece yarısına kadardır. `acik`, `atandi`, `onay_bekliyor`, `duzeltme_bekliyor` Bekleyen grubuna, `devam_ediyor` ve `sorun_devam_ediyor` Devam Eden grubuna, `tamamlandi` ve `kapatildi` Tamamlanan grubuna girer. Acil ve yaklaşan bakım listeleri tamamlanan, kapatılan ve iptal edilen kayıtları dışarıda bırakır.
