# Arıza ve Servis API sözleşmesi

Form yolları `/api/tasks/{taskId}/fault-service` tabanına bağlıdır. FIELD_PERSONNEL ve COMPANY_ADMIN için şirket, güncel atama ve görev türü doğrulanır. Mevcut JWT ve şirket ile atama kapsamı kullanılır.

| Yöntem | Yol eki | Sonuç |
| --- | --- | --- |
| POST | / | Aktif görev için ilk formu açar veya mevcut formu döndürür. |
| GET | / | Mevcut formu, görev özetini, salt okunur bildirimi, kontrol listesini ve saha kayıtlarını döndürür. |
| PUT | /draft | Taslak sürümünü doğrular, formu, cevapları ve değişiklik geçmişini atomik kaydeder. |
| GET | /readiness | Kayıtlı taslağın altı aşamasını, eksikleri, ilerlemeyi ve geçerli kullanım önerilerini döndürür. |

Taslak isteği `version`, `checks`, `operations`, ilk inceleme, teşhis/servis değerlendirmesi, müdahale, sonuç, kullanım önerisi ve takip alanlarını taşır. Her kontrol `itemId` ve `result` içerir. Teknik sınıflandırma listeden okunur. Kayıt çağrısı sınıflandırma veya kaynak talebi için güncelleme yapmaz.

HTTP 400 geçersiz veri veya çelişkili öneriyi, 401 geçersiz oturumu, 403 rol reddini, 404 erişilebilir görevin/formun bulunmamasını ve 409 görev durumu veya sürüm çakışmasını ifade eder.

PDD-012-B yönetici için `/api/tasks/field-operations` listesini ve `/{taskId}`, `/{taskId}/start`, `/{taskId}/history` alt yollarını kullanır. Liste sayfalıdır. Yollar yalnızca şirket içindeki kendi arıza ve servis kontrolü atamalarına açıktır. Genel `/api/tasks` uçları önceki yetki kapsamını korur.
