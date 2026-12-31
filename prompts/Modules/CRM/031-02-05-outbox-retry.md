# PDD-031.2.5 – Outbox Otomatik Retry Mekanizması

Proje dizinleri:

- CRM: `C:\crm Bitirme\CRM`
- Mobil: `C:\MOBİL\ELEVORA Mobile`

Mevcut PDD arşivini, `V32__mobile_assignment_outbox.sql` dosyasını ve Outbox aktarım servislerini incele. Yalnızca eksik otomatik retry mekanizmasını tamamla.

1. Bekleyen ve başarısız görev aktarım kayıtlarının zamanlanmış olarak yeniden gönderilmesini sağla.
2. Mevcut aktarım servisini kullan. Başarılı kayıtları tekrar gönderme.
3. Artan bekleme süresi, maksimum deneme sınırı ve hata kaydı mekanizmasını uygula.
4. Eş zamanlı aktarım, mükerrer işlem, olay sıralaması, görev sürümü ve organizasyon izolasyonu kontrollerini koru.
5. Uygulama yeniden başlatıldığında bekleyen kayıtların işlenmeye devam etmesini sağla.
6. Mevcut commit sonrası aktarım mekanizmasını bozma.

**Kurallar:**

- Mevcut mimariyi koru.
- CRM backend dışındaki projeleri yalnızca gerekli entegrasyon kontrolleri için incele.
- Frontend değişikliği yapma.
- Zorunlu olmadıkça yeni migration oluşturma.
- Migration uygulama, test, build veya analyze çalıştırma.
- Sunucuları başlatma.
- Git commit ve push yapma.
- Promptu PDD arşivine ekle, README indeksini güncelle.
- Sonraki aşamaya geçme.
- Minimum token tüket. Yalnızca ilgili dosyaları incele ve sonucu en fazla 5 maddede raporla.

PDD numarasını mevcut arşivden doğrula; çakışma varsa doğru sırayı kullan.
