# PDD-027.4.3-A – CRM Bağlantı Ön Kontrolü

Tek görev: CRM ve Mobile backend bağlantı yapılandırmasının uyumluluğunu doğrula.



Yalnızca CRM SecurityConfig.java, mobil CRM bağlantı yapılandırması ve ilgili AGENTS.md dosyalarını incele.

- CRM_MOBILE_SERVICE_TOKEN ve MOBILE_CRM_SERVICE_TOKEN değişkenlerinin doğru kullanıldığını doğrula.
- İki backendin aynı token değeriyle haberleşebildiğini yapılandırma üzerinden kontrol et.
- localhost:8081 HTTP bağlantısının yalnızca yerel geliştirme ortamında desteklendiğini doğrula.
- Üretim HTTPS zorunluluğunu koru.
- Uyumsuzluk varsa yalnızca ilgili yapılandırmayı düzelt.
- Gerçek token oluşturma veya dosyalara kaydetme.

İki backend için ortak tokenın güvenli şekilde tanımlanacağı PowerShell başlatma komutlarını ver.



Repo taraması, refactoring, test, build, migration, backend başlatma ve Git işlemi yapma.



Promptu `prompts/Deployment/027-04-03-A-crm-connection-precheck.md` dosyasına değiştirmeden kaydet ve indeksi güncelle.



En fazla 4 maddelik kısa rapor ver ve dur.
