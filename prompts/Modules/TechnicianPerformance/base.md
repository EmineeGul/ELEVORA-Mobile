# TechnicianPerformance — Teknisyen performansı

[PDD-037.01 promptu](037-01-technician-performance.md) · [Altyapı analizi](../../../docs/modules/037-01-technician-performance.md) · [Yetkilendirme](authz.md)

## [PDD-037.02](037-02-technician-performance.md)

`GET /api/performance/me?period=week&date=2027-01-02` organizasyon saatinde gün, pazartesi başlayan hafta veya ay seçer (`day|week|month`). Başlangıç dahil, bitiş hariçtir. Mevcut CRM eşitlemesiyle mobilde bulunan güncel kişisel atamalar kapsanır. Önceki atamalar ve kabulü doğrulanamayan sonuçlar dışarıda kalır.

- `total` mobilde dönemde oluşturulan görevleri, `completion` bunların hesaplama anında tamamlanan payını verir. `completed` ve `closed` bitiş tarihine göre ayrıdır. `onTime` son tarihi bilinen tamamlanmış görevleri esas alır.
- `current` hesaplama anındaki açık işleri gösterir. Onay bekleyenler açık sayılır, gecikmeye girmez. `empty` yalnız seçili dönemi kapsar. `series` tamamlanmaları gün için saatlik, diğer dönemlerde günlük verir. Gelecek dilimler null olur.
- `managerApproval` ve `revision` dönem içinde karara bağlanan kişisel gönderim sürümlerindeki onay ve iade yüzdeleridir. İade alan görevler ve revizyon başlangıçları ayrıca sayılır. Payda sıfırsa yüzde null olur.
- `maintenance` bakım, `intervention` arıza görevlerinin pozitif kayıtlı çalışma sürelerini milisaniye olarak verir. Örnek yoksa ortalama null olur.

Test ve build çalıştırılmadı. Dönem sınırları, yeniden atama, çoklu karar, boş veri ve organizasyon izolasyonu doğrulanmayı bekliyor.
