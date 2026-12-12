# CRM mobil kimlik doğrulama sözleşmesi

Mobile Backend adaptörü aşağıdaki uçları bekler. CRM ekibinin iki servis ucunu ve mobil erişim eşlemesini doğrulayıp uygulaması gerekir.

| CRM ucu | JSON isteği | CRM sorumluluğu |
| --- | --- | --- |
| POST /internal/mobile-auth/login | `email`, `password` | Parolayı CRM sınırında doğrula. Hesap, şirket, üyelik ve erişim kurallarını çöz. |
| POST /internal/mobile-auth/access | `crmOrganizationId`, `crmUserId` | Şirket ve kullanıcı bileşimi için güncel mobil erişimi ve oturum sürümünü döndür. |

Her iki uç hizmet kimliği için `Authorization: Bearer <service-token>` alır. Hizmet kimliği bu uçlarla sınırlanmalı ve ağ bağlantısı HTTPS olmalıdır. `200 application/json` cevabında pozitif tamsayı `crmOrganizationId` ve `crmUserId`, metin alanları `organizationName`, IANA `timeZone`, `firstName`, `lastName`, `email`, boolean `organizationActive`, `userActive`, `mobileAllowed`, metin `role` ve negatif olmayan tamsayı `sessionVersion` bulunur. Erişim ucu istenen CRM kimlik çiftini döndürür.

CRM, WEB/MOBILE/NONE ve mevcut personel bayraklarını `mobileAllowed` alanına kendi yetkili kurallarıyla eşler. Uygun hesapların rolü `COMPANY_ADMIN` veya `FIELD_PERSONNEL` olur. CRM, rol, hesap, şirket üyeliği veya erişim değiştiğinde etkilenen her kullanıcı ve şirket çifti için `sessionVersion` değerini monoton artırır. Parola sıfırlama ve toplu oturum iptali de sürümü artırır. Böylece erişim yeniden açıldığında eski oturum geçersiz kalır.

| CRM sonucu | Adaptör davranışı |
| --- | --- |
| Login 401 | Kimlik bilgileri için genel 401 |
| 403 | Hizmet kimliği doğrulanmış istek için erişim reddi |
| Diğer HTTP durumları, eksik/uyumsuz yanıt, zaman aşımı ve ulaşım hatası | 503 |

Geçersiz hizmet kimliği için CRM, login'deki kullanıcı 401'i ve erişime özel 403'ten farklı bir durum kullanır. Bu sözleşmede bunun için 502 öngörülür. CRM hata gövdeleri mobil API'ye taşınmaz. Yönlendirme izlenmez. CRM bağlantı zaman aşımı 2 saniye, okuma zaman aşımı 3 saniyedir. `MOBILE_CRM_BASE_URL` ve `MOBILE_CRM_SERVICE_TOKEN` çalışma ortamından sağlanır.

[Mevcut CRM analizi](../../08-crm-integration-analysis.md)
