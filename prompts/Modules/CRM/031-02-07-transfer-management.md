# PDD-031.2.7 – CRM Aktarım Durumu ve Manuel Retry Yönetimi

Proje dizinleri:

- CRM: `C:\crm Bitirme\CRM`
- Mobil: `C:\MOBİL\ELEVORA Mobile`

Mevcut PDD arşivini, V32–V34 migration dosyalarını, Outbox servislerini ve CRM görev detay ekranını incele.

1. Görev atama, düzenleme, iptal, yeniden atama, onay ve revizyon olaylarının aktarım durumlarını mevcut CRM görev detay ekranında göster.
2. Bekliyor, aktarılıyor, başarılı, yeniden denenecek ve manuel müdahale gerekiyor durumlarını gerçek backend verisine bağla.
3. Deneme sayısı, son aktarım zamanı ve güvenli hata açıklamasını göster.
4. Yetkili yöneticiler için başarısız aktarımı yeniden deneme işlemi ekle. Mevcut Outbox mekanizmasını kullan; mükerrer işlem, olay sıralaması, eş zamanlılık ve organizasyon izolasyonunu koru.
5. Mevcut CRM tasarımını koru. Yeni bağımsız sayfa oluşturma. Başarılı kayıtların tekrar gönderilmesini engelle.

**Kurallar:**

- Yalnızca gerekli CRM backend ve frontend dosyalarını değiştir.
- Mobil projeyi değiştirme.
- Zorunlu olmadıkça yeni migration oluşturma.
- Migration uygulama; test, build ve analyze çalıştırma.
- Sunucuları başlatma.
- Git commit ve push yapma.
- Promptu PDD arşivine ekle, README indeksini güncelle.
- Sonraki aşamaya geçme.
- Minimum token harca. Sonucu en fazla 5 maddede raporla.
