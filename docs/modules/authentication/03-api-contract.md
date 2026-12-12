# Mobil kimlik doğrulama API sözleşmesi

Gövde `application/json` biçimindedir. Korumalı uçlar `Authorization: Bearer <accessToken>` başlığını kullanır. Kimlik doğrulama yanıtları `Cache-Control: no-store` döndürür.

| Yöntem ve yol | Girdi | Başarı |
| --- | --- | --- |
| POST /api/auth/login | `email`, `password`, `deviceId`, `platform`, isteğe bağlı `deviceName` | 200, token ve profil |
| POST /api/auth/refresh | `refreshToken` | 200, yeni token çifti ve profil |
| POST /api/auth/logout | Bearer başlığı | 204 |
| GET /api/auth/me | Bearer başlığı | 200, güncel profil |

`platform` alanı `ANDROID` veya `IOS` olabilir. E-posta en fazla 254, parola 1024, cihaz kimliği 128 ve cihaz adı 120 karakter olabilir. İstemcinin ilettiği ekstra rol, kullanıcı ve tenant alanları yetki hesabını etkilemez.

Token cevabı `accessToken`, `refreshToken`, `tokenType` (`Bearer`), saniye cinsinden `expiresIn` ve `user` içerir. `user` ve `/me` ortak profil alanlarını kullanır. Alanlar `userId`, `crmUserId`, `firstName`, `lastName`, `email`, `organizationId`, `organizationName` ve `role` değerleridir.

| HTTP | JSON `code` | Durum |
| --- | --- | --- |
| 400 | BAD_REQUEST | Geçersiz gövde veya alan |
| 401 | UNAUTHORIZED | Hatalı kimlik bilgisi, eksik, hatalı, iptal edilmiş veya süresi dolmuş token/oturum |
| 403 | FORBIDDEN | Rol, tenant, hesap durumu veya mobil erişim reddi |
| 429 | TOO_MANY_REQUESTS | Giriş kotası doldu |
| 503 | SERVICE_UNAVAILABLE | CRM yanıtı alınamadı veya doğrulanamadı |
| 500 | INTERNAL_SERVER_ERROR | Beklenmeyen sistem hatası |

Hata gövdesi örneği `{"status":401,"code":"UNAUTHORIZED"}`.
