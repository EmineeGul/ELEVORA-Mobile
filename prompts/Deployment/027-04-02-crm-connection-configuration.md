# PDD-027.4.2 – CRM Bağlantı Yapılandırması ve Etkinleştirme

Proje yolları:

- CRM: `C:\crm Bitirme\CRM`
- Mobile: `C:\Mobil\ELEVORA Mobile`

Tek görev: Mevcut CRM kimlik sağlayıcısının yerel geliştirme ortamında çalışabilmesi için bağlantı yapılandırmasını hazırla.

- CRM backend adresi: localhost:8081.
- Mobile backend portu: 8082.
- Mevcut CRM bağlantı yapılandırmasını ve ortam değişkenlerini yeniden kullan.
- CRM ve mobil backend için aynı servis tokenının güvenli şekilde kullanılmasını sağla.
- Tokenı kaynak koda, loglara veya Git'e yazma.
- Yerel geliştirme yapılandırmasında `mobile.auth.provider=crm` seçeneğini etkinleştir.
- Üretim ortamındaki HTTPS zorunluluğunu koru.
- CRM erişilemediğinde yerel kimlik doğrulamaya otomatik geçiş yapma.
- Mevcut yerel hesapları ve veritabanlarını değiştirme.

Yalnızca ilgili AGENTS.md ve bağlantı yapılandırma dosyalarını incele.



Repo taraması, yeni bağımlılık, refactoring, migration, test, build, backend başlatma ve Git işlemi yapma.



Promptu `prompts/Deployment/027-04-02-crm-connection-configuration.md` dosyasına değiştirmeden kaydet ve indeksi güncelle.



En fazla 4 maddelik kısa rapor ver. Kullanıcının iki backendi hangi ortam değişkenleri ve terminal komutlarıyla başlatacağını, gizli değerleri göstermeden belirt ve dur.
