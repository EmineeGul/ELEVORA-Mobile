# JWT dosya API’si

/api/tasks/{task}/attachments üzerinde GET editable, limit, items, files döndürür. POST multipart file, requestId UUID, category, isteğe bağlı description ve itemId alır. Yeni veya aynı tekrarda 200 ve metaveri döner.

GET /{id} metaveri, /{id}/content SHA-256 doğrulanmış orijinal, /{id}/preview?page=0 PNG ve X-Pages döndürür. PATCH /{id} kategori, açıklama ve bağlantıyı değiştirir. DELETE /{id} mantıksal siler. İkisi 204 döner.

400 biçim veya ilişki, 401 oturum, 403 rol, 404 kapsam, 409 kanıt/durum/istek çakışması, 413 sınır, 503 depolama. Hata gövdesi status ve code içerir.
