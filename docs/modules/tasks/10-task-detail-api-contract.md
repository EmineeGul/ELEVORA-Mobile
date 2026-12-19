# PDD-010 — Görev detayı API sözleşmesi

PDD-020 için timeline=true seçildiğinde GET /api/tasks/{id}/history gerçek olayları eskiden yeniye döndürür. Parametresiz çağrı mevcut sayfa biçimini korur. [Kişisel değerlendirme, rapor ve PDF sözleşmesi](../task-approval-history/05-api-contract.md)

[PDD-017 ek sözleşmesi](../task-completion-workflow/06-api-contract.md) workTime alanını, ara verme, devam, gönderim, onay ve revizyon isteklerini tanımlar.

| Uç | Yanıt |
| --- | --- |
| `GET /api/tasks/{taskId}` | `task`, `technician`, `planning`, `correction`, `checklist`, `photos`, `history`, `action`, `unread` |
| `POST /api/tasks/{taskId}/start` | Başlatılmış görevin güncel detay yanıtı |
| `GET /api/tasks/{taskId}/history?page=0` | En yeni önce 20 kayıt, `items`, `page`, `hasNext` |

Görevin alanları liste ile uyumludur. Detay açıklaması kart özetinin 500 karakter sınırını kullanmaz. `planning` gerçek başlangıç ve oluşturulma zamanını içerir. Başlangıç, son tarih ve bitiş `task` üzerinden şirket saatinde döner. `correction` mevcutsa son CRM iade kaydının nedenidir. `photos` yalnızca atanan personelin bu göreve ait saha fotoğrafı adı, türü ve boyutunu içerir. Dahili depolama referansları yanıtlanmaz.

Geçmiş kaydı kimlik, işlem türü, kullanıcı adı, şirket saatinde işlem zamanı, önceki ve yeni durum ile açıklamayı içerir. Negatif sayfa 400 döner. Geçerli oturum yoksa 401, saha personeli rolü yoksa 403, görev yoksa veya atama kapsamı dışındaysa 404 döner. Başarılı yanıtlar `Cache-Control: no-store` kullanır.

Başlatma isteğinin gövdesi boştur. Gönderilen gövde 400 ile reddedilir. Kullanıcı ve şirket oturumdan, başlangıç zamanı sunucudan gelir. Geçersiz geçiş veya tekrar başlatma 409 döner.
