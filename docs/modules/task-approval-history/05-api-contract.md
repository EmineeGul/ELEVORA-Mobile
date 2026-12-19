# API sözleşmesi

Kök /api/tasks. Geçerli Bearer oturumu gerekir. Başarılı GET çağrıları 200 döner.

| Yol | Yanıt |
| --- | --- |
| /history | items, counts, total, page, hasNext, revision, unread, companyDate |
| /history/statistics | all, pending, correction, completed, cancelled |
| /history/options | field=customerId veya elevatorId, sayısal search ile en çok 50 kimlik |
| /{id}/history?timeline=true | Kronolojik items ve hasNext. Parametresiz eski davranış korundu |
| /{id}/approval-history | Gönderimler, kararlar, açıklamalar, teslim ve sürüm özeti |
| /{id}/reports | Aynı gönderim dizini. Kopyası olmayan kayıtta report boş |
| /{id}/reports/{submission} | İlgili gönderimin rapor içeriği, gönderim ve değerlendirme üst bilgisi |
| /{id}/reports/{submission}/pdf | application/pdf, attachment, no-store. decision beklenen kararı taşır |

Liste ve istatistik parametreleri aşağıdadır.

- search en çok 160 karakter. Görev no, başlık, tip, müşteri ve asansör kimliği ile rapor numarası aranır.
- status için all, pending, correction, completed, cancelled. type için bakim, ariza, kontrol.
- signature için SIGNED, UNSIGNED, INVALID, EMPTY. customerId ve elevatorId pozitif sayıdır.
- dateFrom ve dateTo birlikte YYYY-MM-DD biçiminde verilir.
- sort için newest, oldest, updated veya priority. Eşitlikte görev kimliği azalan sıradadır.
- page sıfırdan başlar. size varsayılan 20, üst sınır 50. Sonraki liste sayfasında revision önceki yanıttan alınır. Ayrıntı sayfası 20 satırdır.

400 geçersiz aralık veya parametre, 401 oturum, 403 rol, 404 kapsam dışı kayıt veya bulunmayan rapor, 409 değişen liste veya karar, 413 PDF boyutu, 503 belge üretim hatası. Karar değiştiğinde liste yenilenmelidir. Revizyon ve gönderim [mevcut API](../task-completion-workflow/06-api-contract.md) üzerinden yürür.
