# PDD-031.2.1 – Görev İptal Senkronizasyonu

CRM: C:\crm Bitirme\CRM\
Mobil: C:\Mobil\ELEVORA Mobile



Tek görev: CRM'de iptal edilen görevin mobile güvenli şekilde yansıtılması.

- CRM iptal işlemi başarılı commit sonrasında mobile aktarılsın.
- Mobil görev iptal durumuna geçsin, aktif sayaç durdurulsun.
- İptal edilen görevde yeni saha işlemleri backend ve frontend üzerinden engellensin.
- Önceki kayıtlar, fotoğraflar ve işlem geçmişi korunsun.
- Teknisyene iptal bildirimi oluşturulsun.
- Organizasyon, personel, olay sürümü ve mükerrer işlem kontrolleri korunsun.
- Aktarım başarısızlığı kaydedilsin; başarı gibi gösterilmesin.

Mevcut entegrasyon altyapısını kullan. Kalıcı otomatik tekrar mekanizmasını sonraki aşamaya bırak.



Yalnızca ilgili dosyaları ve AGENTS.md talimatlarını incele. Tüm repoyu tarama. Zorunlu olmadıkça migration oluşturma. Test, build, analyze, commit veya push yapma.



Promptu arşivle, README indeksini güncelle. En fazla 5 maddelik sonuç raporu ver ve dur.
