# TechnicianPerformance — Teknisyen performansı

[PDD-037.01 promptu](037-01-technician-performance.md) · [Altyapı analizi](../../../docs/modules/037-01-technician-performance.md) · [Yetkilendirme](authz.md)

## [PDD-037.05](037-05-performance-audit.md) ve [PDD-037.06](037-06-performance-usability.md)

İlk istekte tarih gönderilmez. API organizasyonun yerel gününü seçip `date` ile döndürür. Türkiye için `Europe/Istanbul` kullanılır. Sonraki seçimler takvim gününe, pazartesi başlayan haftaya veya aya göre ilerler.

037.01 incelemesinde görev başına tek CRM kimliği ve görev başına tek gönderim sürümü kaydı sağlayan organizasyon kapsamlı benzersizlik kısıtları görüldü. Görev, karar ve revizyon olayları ayrı toplanır. Oluşturulan görevlerden iptal edilenler toplamda ve tamamlama paydasında kalır, başarıya ve açık işlere girmez. Son tarihi eksik tamamlamalar zamanında bitirme paydasından çıkar. Yerel ve CRM kararları ayrı sayılır. İade alan tekil görev ve başlatılan revizyon farklı göstergelerdir.

Ekran tarih geçişlerini, grafik ölçeğini ve eksik ölçümleri açıklar. Güncel dağılım tamamlanan, iptal edilen ve diğer görevleri ayırır. Manuel doğrulamada ay ve hafta sınırları, boş dönem, hızlı filtre değişimi, büyük yazı ve hesap geçişi kontrol edilmeli. Kaynak incelemesi yapıldı. Canlı veri ve çalışma doğrulaması yapılmadı.

## [PDD-037.03](037-03-performance-screen.md) ve [PDD-037.04](037-04-performance-charts.md)

Saha personeli ana sayfadan veya Profil ve Ayarlar üzerinden Performansım ekranını açar. Haftalık görünümle başlar. Gün, hafta, ay ve tarih seçiminde kartlar ve grafikler tek API yanıtıyla yenilenir. Güncel iş yükü dönemden bağımsızdır.

Dağılım, dönemde oluşturulanların tamamlanan ve diğer görevler olarak ayrımını gösterir. Eğilim bitiş tarihine göre saatlik veya günlüktür. Süre çubukları ölçülmüş bakım ve müdahale ortalamalarını karşılaştırır. Boş dönemde güncel iş yükü görünür. Hata durumunda yeniden deneme sunulur. Görsel doğrulama bekliyor.

## [PDD-037.02](037-02-technician-performance.md)

`GET /api/performance/me?period=week&date=2027-01-02` organizasyon saatinde gün, pazartesi başlayan hafta veya ay seçer (`day|week|month`). Başlangıç dahil, bitiş hariçtir. Mevcut CRM eşitlemesiyle mobilde bulunan güncel kişisel atamalar kapsanır. Önceki atamalar ve kabulü doğrulanamayan sonuçlar dışarıda kalır.

- `total` mobilde dönemde oluşturulan görevleri, `completion` bunların hesaplama anında tamamlanan payını verir. `completed` ve `closed` bitiş tarihine göre ayrıdır. `onTime` son tarihi bilinen tamamlanmış görevleri esas alır.
- `current` hesaplama anındaki açık işleri gösterir. Onay bekleyenler açık sayılır, gecikmeye girmez. `empty` yalnız seçili dönemi kapsar. `series` tamamlanmaları gün için saatlik, diğer dönemlerde günlük verir. Gelecek dilimler null olur.
- `managerApproval` ve `revision` dönem içinde karara bağlanan kişisel gönderim sürümlerindeki onay ve iade yüzdeleridir. İade alan görevler ve revizyon başlangıçları ayrıca sayılır. Payda sıfırsa yüzde null olur.
- `maintenance` bakım, `intervention` arıza görevlerinin pozitif kayıtlı çalışma sürelerini milisaniye olarak verir. Örnek yoksa ortalama null olur.

Test ve build çalıştırılmadı. Dönem sınırları, yeniden atama, çoklu karar, boş veri ve organizasyon izolasyonu doğrulanmayı bekliyor.
