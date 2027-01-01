# Kimlik doğrulama

- [PDD-036.06](../../docs/modules/036-06-qr-security.md) QR çözümlemede servis kimliği hatası kullanıcı oturumundan ayrı işlenir. Yanıt öncesinde oturum tekrar denetlenir.

[Bağımsız mobil giriş](007-B-independent-mobile-authentication.md) ve [CRM girişi](027-02-02-crm-mobile-login-endpoint.md) ayrı PDD’lerde kayıtlıdır. [Oturum politikası](033-01-session-policy.md), [güvenli saklama](028-06-secure-token-storage.md), [eşzamanlı yenileme](028-04-concurrent-token-refresh.md) ve [çıkışta hesap izolasyonu](033-02-logout-account-isolation.md) oturum yaşam döngüsünü tanımlar.

[Yetkilendirme](Authorization.md) · [Oturum testleri](../Testing/033-09-1-session-tests.md)
