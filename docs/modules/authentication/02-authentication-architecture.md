# Kimlik doğrulama mimarisi

`AuthController` doğrulanan istek DTO'larını `AuthService` arayüzüne aktarır. `AuthServiceImpl`, CRM kimlik istemcisini, transaction'ları ve tenant kapsamlı JPA sorgularını koordine eder. `ProfileMapper`, yerel kimlik ve güncel CRM verisinden profil DTO'su üretir. `MobileSecurityConfig` stateless HTTP zincirini ve method security'yi etkinleştirir.

| Entity | Repository | Tablo |
| --- | --- | --- |
| Organization | OrganizationRepository | organizasyonlar |
| MobileUser | MobileUserRepository | kullanicilar |
| Role | RoleRepository | roller |
| UserRole | UserRoleRepository | kullanici_rolleri |
| MobileDevice | MobileDeviceRepository | mobil_cihazlar |
| MobileSession | MobileSessionRepository | mobil_oturumlar |

Organizasyon CRM dış kimliğiyle, kullanıcı yerel organizasyon ve CRM kullanıcı kimliğinin bileşimiyle eşlenir. Organizasyon upsert'i eşzamanlı izdüşüm yazmalarını şirket bazında sıralar. Kullanıcı, rol, cihaz ve oturum aynı transaction'da yazılır. `UserRole.Key` V1'deki bileşik birincil anahtarı eşler. V2 yalnızca iki sabit rol kaydını idempotent biçimde ekler.

Bearer filtresi, imza kontrolünden sonra oturum, yerel tenant, kullanıcı, cihaz, rol ve CRM erişimini doğrular. `TenantContext` yerel şirket kimliğini Spring Security bağlamından sunar. `MobilePermissions` rolü işlev yetkileriyle eşler. Veri kaynağı kapalı `bootstrap` profili istekleri reddeder.

[API](03-api-contract.md) · [Oturum güvenliği](06-security-and-session-management.md)
