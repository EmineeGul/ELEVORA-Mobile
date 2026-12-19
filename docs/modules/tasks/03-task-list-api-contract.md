# PDD-009 — Görev listesi API sözleşmesi

PDD-020 kişisel geçmiş listesi görev listesi filtrelerinden bağımsız olarak [GET /api/tasks/history](../task-approval-history/05-api-contract.md) üzerinden yüklenir. Kişisel yönetici erişimi atanmış arıza ve kontrol işleriyle sınırlıdır.

`GET /api/tasks` ve `GET /api/tasks/customers` geçerli saha personeli Bearer oturumu ister. Başarılı istek 200, geçersiz parametre 400, kimlik doğrulama hatası 401, erişim reddi 403 döner. Yanıtlar `Cache-Control: no-store` başlığını taşır.

| `GET /api/tasks` parametresi | Değer |
| --- | --- |
| `search` | En çok 240 karakter. Boş değer filtresizdir. |
| `status` | `pending`, `inProgress`, `approval`, `completed`, `correction`, `cancelled`, `dashboardPending` |
| `type` | `bakim`, `ariza`, `kontrol`, `montaj`, `muayene`, `ziyaret`, `malzeme`, `idari`, `diger` |
| `priority` | `dusuk`, `orta`, `yuksek`, `kritik` |
| `customerId` | Pozitif müşteri referansı |
| `range` | `today`, `week`, `month` |
| `dateFrom`, `dateTo` | Birlikte gönderilen kapsayıcı ISO tarihler. `range` ile birleştirilmez. |
| `urgent` | `true` aktif yüksek ve kritik görevleri sınırlar. |
| `dashboardToday` | `true` PDD-008 geçişlerinde iptal edilenleri dışarıda bırakır. Arayüz `range=today` ile gönderir. |
| `sort` | `priority` varsayılan, `scheduled` artan planlanan başlangıç |
| `page`, `size` | İlk sayfa 0, varsayılan boyut 20, boyut aralığı 1–100 |

Yanıt `items`, `total`, `page`, `size`, `totalPages`, `hasNext`, `counts`, `unread` ve `companyDate` alanlarını içerir. Sayaçlar `all`, `pending`, `inProgress`, `approval`, `completed` alanlarını taşır.

Görev alanları `id`, `number`, `title`, `type`, `status`, `priority`, `customerId`, `elevatorId`, `description`, `scheduled`, `deadline`, `completedAt`, `overdue`, `progress` ve `approval` şeklindedir. Açıklama özeti en çok 500 karakterdir. Tarih-saatler şirket saat diliminde ISO yerel değerlerdir. Varsa `progress` içinde `answered` ve `total` bulunur. `approval` son onay kaydının durumudur.

`GET /api/tasks/customers?search=42` yetkili görevlerle ilişkili benzersiz müşteri referanslarını döndürür. Arama bütün yetkili referanslara uygulanır. İlk 50 eşleşme artan sırayla gelir.
