# REST sözleşmesi

Yollar /api/tasks/{id} altındadır. JWT zorunludur. FIELD_PERSONNEL kendi görevinde, COMPANY_ADMIN kendi arıza veya kontrol görevinde çalışır. Başarılı yanıt HTTP 200 döner.

| Yöntem | Yol | İstek | Yanıt |
|---|---|---|---|
| GET | /report | Gövdesiz | ServiceReport |
| GET | /report/readiness | Gövdesiz | percent, sections, errors. Eski kayıtta boş olabilir |
| GET | /report/preview | Gövdesiz | Salt okunur sunulan ServiceReport |
| PUT | /report/draft | ReportDraft | Güncel ServiceReport |
| POST | /submit | Submission | TaskDetail |

ServiceReport içinde detail, editable, historical, content, draft, sourceHash, readiness, submittedAt, breakMilliseconds ve events bulunur. content.draft teknik formu, draft servis raporunu belirtir. content.formVersion teknik kilit sürümüdür. Eski gönderimlerde servis raporu ve hazırlık bulunmayabilir.

content.materials aktif kullanım, değişim ve ihtiyaç satırlarını içerir. content.quantitiesByUnit yalnız kullanım ve değişim miktarlarını kendi ölçü biriminde toplar. content.evidenceItems kanıt gereken madde kimliklerini verir. content.attachments fiziksel yol içermez. historical=true olduğunda içerik son gönderimden gelir.

İlk taslak örneği

```json
{"sourceHash":"GET yanıtındaki sourceHash","lockVersion":0,"description":"Kapı kontrolleri yapıldı.","recommendations":"","suggestions":["MONITOR"],"declared":true}
```

Öneriler NONE, MONITOR, SERVICE, PART veya SAFETY olabilir. Sonraki kayıtta güncel draft.lockVersion gerekir. Süre ve kimliği sunucu belirler.

Gönderim örneği

```json
{"version":3,"reportVersion":2,"lockVersion":4,"contentHash":"draft.contentHash değeri","deliveryVersion":1}
```

Hazırlık yanıtı örneği

```json
{"percent":80,"sections":{"Görev bilgileri":true,"Teknik işlem ve kontroller":true,"Son teknik değerlendirme":true,"Servis raporu açıklaması":true,"Teknisyen beyanı":false},"errors":[]}
```

400 geçersiz alan veya boyut, 401 eksik/geçersiz oturum, 403 rol engeli, 404 kapsam dışı görev, 409 değişmiş sürüm veya görev durumu, 422 eksik ya da çelişkili içerik. Standart hata yönetimi kullanılır. Yalnız çalışan ve düzenlenebilir form kaydedilebilir. Gönderim için tüm zorunlu bölümler, güncel beyan ve [geçerli teslim sürümü](../customer-signature-delivery/05-api-contract.md) gerekir.
