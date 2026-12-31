# PDD-027.2.3 – CRM Mobil Access Endpointi

Yalnızca CRM backendinde `/internal/mobile-auth/access` endpointini oluştur.

- Mevcut `RestCrmAuthenticationClient` ve `CrmIdentityValidator` sözleşmesindeki HTTP metoduna, istek ve yanıt yapısına uy.
- Kullanıcının ve şirketinin aktifliğini, şirket aidiyetini ve MOBILE_ONLY erişim yetkisini doğrula.
- Zorunlu parola değişikliği bekleyen hesapları reddet.
- Yetkili mobil kullanıcı rolü FIELD_PERSONNEL olarak kalsın.
- WEB hesaplarına mobil erişim verme.
- Mevcut servis tokenı korumasını kullan.
- Önceki login endpointini ve web girişini bozma.
- Mobil kimlik sağlayıcısını henüz değiştirme.

Yalnızca ilgili AGENTS.md, mobil adaptör sözleşmesi ve gerekli CRM dosyalarını incele.



Repo taraması, refactoring, yeni bağımlılık, migration, test, build, backend başlatma ve Git işlemi yapma.



Promptu mobil projede `prompts/Security/027-02-03-crm-mobile-access-endpoint.md` dosyasına değiştirmeden kaydet ve indeksi güncelle.



En fazla 4 maddelik kısa sonuç raporu ver ve dur.
