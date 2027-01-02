Mobil: `C:\MOBİL\ELEVORA Mobile`\
CRM: `C:\crm Bitirme\CRM`



Neon Free plan, Frankfurt, production, PostgreSQL 18.7 hazır.

- elevora_mobile / elevora_mobile_user
- elevora_crm / elevora_crm_user
- İki kullanıcıyla TLS bağlantısı manuel PASS.
- PostgreSQL 17.9 araçları mevcut.

PDD-038.04:\
İki yerel DB'nin tam yedeğini al. Yedek bütünlüğünü, PostgreSQL 17→18 uyumluluğunu ve Neon kapasitesini doğrula. Gerçek kişisel verilerin yurt dışına aktarım uygunluğunu kontrol et. Buluta taşıma öncesinde açık onay iste.


Yerel DB'leri değiştirme. Onaysız veri taşıma, ücretli işlem, deploy, build ve Git işlemi yapma. İki PDD'yi ayrı arşivle. Minimum token kullan. PASS/PARTIAL/BLOCKED bildir.
