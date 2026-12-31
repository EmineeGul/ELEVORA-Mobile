# PDD-027.2.1 – CRM Servis Kimlik Doğrulaması

Yalnızca CRM backendinde `/internal/mobile-auth/**` endpointleri için Bearer servis tokenı doğrulama altyapısını hazırla.

- Mevcut Spring Security yapılandırmasını yeniden kullan.
- Servis tokenını ortam değişkeninden al.
- Eksik veya geçersiz token ile erişimi engelle.
- Tokenı kaynak koda, loglara veya Git'e yazma.
- Mevcut CRM kullanıcı girişini ve yetkilendirmesini bozma.
- Henüz login ve access endpointlerini oluşturma.
- Mobil kimlik sağlayıcısını değiştirme.

Yalnızca ilgili AGENTS.md ve CRM güvenlik yapılandırma dosyalarını incele. Repo taraması, refactoring, migration, yeni bağımlılık, test, build, backend başlatma ve Git işlemi yapma.



Promptu mobil projede `prompts/Security/027-02-01-crm-service-authentication.md` dosyasına değiştirmeden kaydet ve indeksi güncelle.



En fazla 4 maddelik kısa sonuç raporu ver ve dur.
