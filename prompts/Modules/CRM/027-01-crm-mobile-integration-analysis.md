# PDD-027.1 – CRM ve Mobil Entegrasyon Altyapısı İncelemesi

ELEVORA CRM ile ELEVORA Mobile entegrasyonuna başlayacağız.



Proje konumları:

- CRM: `C:\crm Bitirme\CRM`
- Mobile: `C:\Mobil\ELEVORA Mobile`

Mevcut mimari:

- CRM Backend: 8081
- Mobile Backend: 8082
- CRM veritabanı: crm_system_db
- Mobile veritabanı: elevora_mobile_db

İki backend ve iki veritabanı ayrı kalacak.

## Tek görev

Yalnızca mevcut entegrasyon altyapısını incele:

- Mobil taraftaki CRM kimlik doğrulama adaptörü.
- entegrasyon_kuyrugu ve entegrasyon_kayitlari tablolarının mevcut kullanım durumu.
- CRM tarafında mobil entegrasyon için hazırlanmış endpointler.
- Mevcut backendler arası iletişim ve güvenlik yapılandırması.

Hangi bileşenlerin yeniden kullanılabileceğini ve ilk bağlantı için neyin eksik olduğunu belirle.

## Kesin token sınırları

- Bütün projeleri tarama.
- Yalnızca ilgili AGENTS.md ve doğrudan entegrasyonla ilgili dosyaların gerekli bölümlerini oku.
- Önceki PDD belgelerini topluca okuma.
- Frontend dosyalarını inceleme.
- Gereksiz terminal komutları çalıştırma.
- Kod geliştirme veya refactoring yapma.
- Veritabanlarını değiştirme.
- Test, analyze, Maven veya build çalıştırma.
- Backendleri başlatma.
- Git commit veya push yapma.
- Belirtilen proje yolları erişilebilir değilse geniş çaplı arama yapmadan bildir.

## PDD arşivleme

Promptu değiştirmeden mobil projede şu dosyaya kaydet:



`prompts/Modules/CRM/027-01-crm-mobile-integration-analysis.md`



Prompt indeksini güncelle.



En fazla 5 maddelik, 200 kelimeyi aşmayan sonuç raporu ver. Mevcut altyapıyı, eksikleri ve önerilen ilk bağlantı adımını belirt.



PDD-027.2 aşamasına geçme.
