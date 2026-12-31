# PDD-027.3.3 – CRM Kimlik Eşleştirme Servisi

Tek görev: Mobil backendde doğrulanmış CRM kimliğini yerel organizasyon ve kullanıcı kayıtlarıyla eşleştiren işlemsel servisi geliştir.

- Mevcut OrganizationRepository, MobileUser ve ilgili repository metotlarını yeniden kullan.
- Şirketi CRM organizasyon ID üzerinden eşleştir.
- Kullanıcıyı organizasyon ID ve CRM kullanıcı ID üzerinden eşleştir.
- Kayıt yoksa doğrulanmış CRM bilgileriyle oluştur.
- Mevcut kayıt varsa gerekli kimlik bilgilerini güncelle.
- Yalnızca doğrulanmış FIELD_PERSONNEL kimliğini kabul et.
- Eşzamanlı girişlerde mükerrer kayıt oluşmasını mevcut UNIQUE kısıtlarıyla güvenli şekilde önle.
- İşlemleri atomik gerçekleştir.
- E-posta üzerinden otomatik hesap birleştirme yapma.
- Yerel hesapları, parolaları ve mevcut görev ilişkilerini bozma.
- CRM parolasını mobil veritabanına kaydetme.

Henüz aktif kimlik sağlayıcısını değiştirme.



Yalnızca ilgili AGENTS.md, entity, repository ve kimlik eşleştirme dosyalarını incele.



Repo taraması, migration, refactoring, yeni bağımlılık, test, build, backend başlatma ve Git işlemi yapma.



Promptu `prompts/Modules/CRM/027-03-03-crm-transactional-identity-mapping.md` dosyasına değiştirmeden kaydet ve indeksi güncelle.



En fazla 4 maddelik kısa sonuç raporu ver ve dur.
