# TechnicianPerformance — Yetkilendirme

[PDD-037.01](../../../docs/modules/037-01-technician-performance.md) kapsamında önerilen erişim kişiseldir. Organizasyon ve kişi sunucu oturumundan alınır. CRM Web şirket yöneticisinin mevcut personel raporu korunur. Mobil ekip görünümü ayrıca yetkilendirilmeden açılmaz.

PDD-037.02 kapsamında `GET /api/performance/me` yalnız `FIELD_PERSONNEL` rolüne açıktır. TenantContext kişi ve organizasyonu sağlar. API yalnız period ve date kabul eder ve no-store döner. Kararlarda gönderen, atama ve kabul zamanı, revizyonlarda olay sahibi ve kabul zamanı kontrol edilir. Yerel kararlarda atama kimliği yoksa mevcut kabul ve gönderen esas alınır.

PDD-037.03 ve PDD-037.04 ekranı oturuma bağlı yetkili istemciyi kullanır. Yalnız dönem ve tarih gönderilir. Rol, kullanıcı, organizasyon veya oturum değişince sonuçlar gizlenir. Veriler kalıcı olarak saklanmaz. Önceki filtre isteklerinin geç yanıtları yok sayılır.

[Modül](base.md) · [Genel kurallar](../../Security/Authorization.md)
