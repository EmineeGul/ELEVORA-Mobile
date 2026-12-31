# PDD-027.4.1 – CRM Mobil Kimlik Sağlayıcısı

Tek görev: Mobil backendde CRM tabanlı kimlik sağlayıcısını mevcut kimlik doğrulama mimarisine ekle veya mevcut sağlayıcıyı tamamla.

- RestCrmAuthenticationClient, CrmIdentityValidator ve CrmIdentityMappingService bileşenlerini yeniden kullan.
- Giriş bilgilerini CRM login endpointi üzerinden doğrula.
- Doğrulanmış FIELD_PERSONNEL kimliğini yerel kayıtlarla eşleştir.
- Mevcut mobil JWT ve oturum oluşturma mekanizmasını kullan.
- Erişim doğrulamasında CRM access endpointini kullan.
- CRM erişilemezse veya kimlik doğrulanamazsa erişimi reddet. Yerel doğrulamaya otomatik geçme.
- CRM parolasını kaydetme.
- Yerel kimlik sağlayıcısını koru.
- CRM sağlayıcısını yapılandırma üzerinden seçilebilir yap ancak henüz varsayılan olarak etkinleştirme.

Yalnızca ilgili AGENTS.md ve kimlik doğrulama sınıflarını incele.



Frontend değişikliği, repo taraması, refactoring, migration, yeni bağımlılık, test, build, backend başlatma ve Git işlemi yapma.



Promptu `prompts/Modules/CRM/027-04-01-crm-mobile-identity-provider.md` dosyasına değiştirmeden kaydet ve indeksi güncelle.



En fazla 4 maddelik kısa sonuç raporu ver ve dur.
