# ELEVORA Mobile veritabanı tasarımı

PDD-003, saha operasyonları için PostgreSQL 17 uyumlu 22 tabloluk başlangıç modelini tanımlar. React CRM ve Flutter Mobile ayrı uygulamalardır. Her uygulamanın Spring Boot backend’i ve PostgreSQL veritabanı ayrıdır. Her backend yalnız kendi veritabanına erişir ve ortak işlemler REST üzerinden yürütülür. Flutter veri erişimini Mobile Backend üzerinden yapar. [Katmanlı mimari](../architecture/README.md)

| Veri | Yetkili kaynak | Mobil kullanım |
| --- | --- | --- |
| Şirket, hesap, temel izin, müşteri ve asansör | CRM | Tenant ve kullanıcı eşlemesi, yetkili CRM okuması, görevde asgari dış kimlikler |
| Görev, atama, bakım planı, destek talebi | CRM | Yetki kapsamlı görev izdüşümü, işlem ve sürüm önkoşulları |
| Kabul edilmiş sonuç ve yönetici kararı | CRM | CRM cevabıyla güncellenen durum ve karar geçmişi |
| Oturum, cihaz, izinli profil alanları, form, saha verisi, bildirim ve aktarım | Mobile Backend | Mobil çalışma, geçmiş, aktarım ve mobil kullanıcı deneyimi |

Fiziksel isimler ASCII `snake_case` kullanır. Yerel sayısal PK için identity ve CRM kimlikleri için BIGINT kullanılır. Oturum, komut ve korelasyon UUID’dir. Zaman anları TIMESTAMPTZ, yalnız takvim günü gerekirse DATE kullanılır. Bu modelde yalnız takvim günü gerektiren yerel sütun bulunmaz. Para NUMERIC(12,2), miktar NUMERIC(12,3), uzun metin TEXT, sınırlandırılmış metin VARCHAR ve esnek, şema doğrulamalı yapı JSONB kullanır.

CRM dış referansı CRM organizasyon kimliği ile birlikte anlam kazanır. Yerel FK’ler şirket kimliğini taşır. Backend oturumdan tenant ve rolü çözer, saha erişiminde güncel atamayı denetler. Veritabanları arasında fiziksel ilişki kurulmaz. Müşteri, asansör, stok ve lisans yönetimi CRM veya proje kapsamı sınırları içinde kalır. RLS, depolama ve çevrimdışı kapsam açık kararlardır. [Güvenlik](08-database-security.md) · [Açık kararlar](10-open-design-decisions.md)

## Dokümanlar

- [Tablo kataloğu](02-table-catalog.md)
- [Veri sözlüğü](03-data-dictionary.md)
- [İlişkiler](04-database-relationships.md)
- [ER diyagramı](05-database-erd.md)
- [Kısıtlamalar ve indeksler](06-constraints-and-indexes.md)
- [CRM veri eşlemesi](07-crm-data-mapping.md)
- [Güvenlik](08-database-security.md)
- [Gereksinim izlenebilirliği](09-database-requirements-traceability.md)
- [Açık kararlar](10-open-design-decisions.md)

[Özgün PDD-003](../prompts/003-database-design.md)
