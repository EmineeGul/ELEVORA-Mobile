# PDD-021.1 – Temel Takvim Arayüzü

ELEVORA Mobile projesinde yalnızca Takvim ve Bakım Planları ekranının temel Flutter arayüzünü geliştir.



Paylaştığım görseli tasarım referansı olarak kullan.

## Yapılacak tek iş

Mevcut alt navigasyondaki Takvim sekmesine çalışan bir aylık takvim ekranı ekle.



Ekranda şunlar bulunmalıdır:

- Mevcut ELEVORA üst uygulama çubuğu.
- “Takvim ve Bakım Planları” başlığı.
- “Görevlerinizi ve planlanan bakım ziyaretlerinizi takip edin.” açıklaması.
- Günlük, Haftalık ve Aylık görünüm seçim alanı. Bu aşamada yalnızca Aylık görünüm çalışmalıdır. Diğer seçenekleri sonraki aşamaya kadar pasif tut.
- Dinamik ay ve yıl başlığı.
- Önceki ve sonraki aya geçiş.
- Çalışan Bugün butonu.
- Pazartesi ile başlayan aylık takvim ızgarası.
- Türkçe gün ve ay isimleri.
- Tarih seçme işlevi.
- Bugünün tarihi ile seçilen tarihin farklı biçimde gösterilmesi.
- Önceki ve sonraki aya ait günlerin soluk gösterilmesi.
- Seçilen tarihin takvim altında gösterilmesi.

Mevcut lacivert ve turkuaz tasarım dilini koru. Mevcut beş sekmeli alt navigasyonu değiştirme. Takvim sekmesini aktif göster.



Öncelikle standart Flutter bileşenlerini kullan. Yeni bağımlılık ekleme.

## Kapsam sınırı

Bu aşamada:

- Backend geliştirme.
- Veritabanı değişikliği yapma.
- Migration oluşturma.
- API bağlantısı kurma.
- Görev kartları oluşturma.
- İstatistik hesaplama.
- Filtreleme geliştirme.
- Sahte görev veya bakım verisi oluşturma.
- Günlük ve haftalık görünümü geliştirme.

Bunlar sonraki PDD adımlarında ayrı ayrı yapılacaktır.

## Token tasarrufu kuralları

- Bütün projeyi tarama.
- Yalnızca ilgili takvim, navigasyon ve gerekli ortak tema dosyalarını incele.
- Varsa ilgili AGENTS.md talimatlarını uygula.
- Önceki PDD belgelerinin tamamını okuma.
- Mevcut çalışan kodları gereksiz yere değiştirme.
- Kapsam dışı refactoring yapma.
- Test yazma veya çalıştırma.
- Flutter analyze, Flutter build veya Maven komutlarını çalıştırma.
- Backend ve emülatörü başlatma.
- Manuel testleri kullanıcı gerçekleştirecektir.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu eksiksiz ve değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Calendar/021-01-calendar-base-ui.md`



Prompt indeksine ilgili kaydı ekle.



Stitch promptunu arşivleme. Kullanıcı daha sonra ekleyecektir.

## Sonuç raporu

En fazla 5 maddede bildir:

- Oluşturulan dosyalar.
- Değiştirilen dosyalar.
- Tamamlanan işlevler.
- Varsa karşılaşılan engel.
- PDD arşiv dosyası.

Görevi gerçekleştir ve dur. PDD-021.2 aşamasına kendiliğinden geçme.
