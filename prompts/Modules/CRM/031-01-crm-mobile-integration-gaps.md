# PDD-031.1 – CRM ve Mobil Bütüncül Entegrasyon Eksiklerinin Tespiti

CRM: C:\crm Bitirme\CRM\
Mobil: C:\Mobil\ELEVORA Mobile



Tek görev: İki sistem arasındaki mevcut entegrasyonun eksiklerini belirle.



Mevcut entegrasyon servisleri, endpoint sözleşmeleri, ilgili frontend bağlantıları ve veritabanı şemaları üzerinden şu konuları kontrol et:

- Görev atama, iptal, yeniden atama, onay ve revizyon.
- Müşteri, asansör, bakım planı ve personel tutarlılığı.
- Stok ve kullanılan malzeme ilişkisi.
- Başarısız aktarım, tekrar mekanizması ve veri tutarlılığı.
- Bildirimler, dashboard, takvim ve müşteri ekranlarındaki eksik gerçek veriler.
- Veritabanı ilişkileri, izolasyon, mükerrer kayıt ve migration durumu.
- Güvenlik ve uzak sunucuya dağıtım eksikleri.

Yalnızca gerçek eksikleri raporla. Her bulguda ilgili dosyayı ve kısa kanıtı belirt. TAMAM, KISMİ, EKSİK veya DOĞRULANAMADI olarak sınıflandır.



Token tasarrufu:

- Tüm repoyu tarama.
- Yalnızca doğrudan ilgili dosyaları ve AGENTS.md talimatlarını incele.
- Önceki PDD belgelerini topluca okuma.
- Kanıt bulunamazsa gereksiz araştırmayı uzatma.
- Kod veya veritabanı değiştirme.
- Test, build, analyze, commit veya push yapma.

Promptu arşivle, README indeksini güncelle.



En fazla 15 gerçek eksik, öncelik sırası ve önerilen tek sonraki geliştirme görevini raporla. Dur.
