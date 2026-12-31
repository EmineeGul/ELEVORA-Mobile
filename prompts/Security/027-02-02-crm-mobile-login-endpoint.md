# PDD-027.2.2 – CRM Mobil Login Endpointi

Yalnızca CRM backendinde `POST /internal/mobile-auth/login` endpointini oluştur.

- Mobil `RestCrmAuthenticationClient` sınıfındaki mevcut istek ve yanıt sözleşmesine uy.
- Mevcut CRM kullanıcı doğrulama ve parola kontrol mekanizmasını yeniden kullan.
- MOBILE_ONLY kullanıcılarının yetkili mobil girişini destekle.
- Pasif kullanıcıları, pasif şirketleri ve yetkisiz rolleri reddet.
- PDD-027.2.1 servis tokenı korumasını muhafaza et.
- Mevcut web giriş davranışını değiştirme.
- Parola, token veya hassas bilgileri loglama.
- Henüz access endpointini oluşturma ve mobil kimlik sağlayıcısını değiştirme.

Yalnızca ilgili AGENTS.md, mobil adaptörün sözleşmesi ve gerekli CRM kimlik doğrulama dosyalarını incele.



Tüm repo taraması, refactoring, yeni bağımlılık, migration, test, build, backend başlatma ve Git işlemi yapma.



Promptu mobil projede `prompts/Security/027-02-02-crm-mobile-login-endpoint.md` dosyasına değiştirmeden kaydet ve indeksi güncelle.



En fazla 4 maddelik kısa sonuç raporu ver ve dur.
