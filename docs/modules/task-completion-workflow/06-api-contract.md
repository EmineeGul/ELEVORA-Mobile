# REST sözleşmesi

Tüm yollar /api/tasks altında oturum gerektirir. id görev, approval onay kaydı kimliğidir.

| Yöntem ve yol | İstek | Başarı |
|---|---|---|
| POST /{id}/pause | Gövdesiz | 200 TaskDetail |
| POST /{id}/resume | Gövdesiz | 200 TaskDetail |
| POST /{id}/submit | [PDD-019](../customer-signature-delivery/05-api-contract.md) ile version, reportVersion, lockVersion, contentHash ve deliveryVersion | 200 TaskDetail |
| POST /{id}/revision/start | Gövdesiz | 200 TaskDetail |
| GET /approvals | Şirket yöneticisi | 200 id, taskId, sender, submittedAt ve content içeren liste |
| POST /approvals/{approval}/approve | Gövdesiz | 204 |
| POST /approvals/{approval}/revision | {"explanation":"Kapı kontrolünü gözden geçirin"} | 204 |

Mevcut GET /{id} ve GET /field-operations/{id} yanıtları task.status, task.approval, correction ve workTime (milliseconds, running, paused) içerir. GET /{id}/maintenance/readiness ve GET /{id}/fault-service/readiness eksikleri errors ile bildirir.

400 geçersiz istek, 401 oturum, 403 rol, 404 erişilemeyen kayıt, 409 geçiş veya sürüm çakışması, 422 hazır olmayan form. Yanıt kaybolduğunda sunucu durumu yeniden okunur.
