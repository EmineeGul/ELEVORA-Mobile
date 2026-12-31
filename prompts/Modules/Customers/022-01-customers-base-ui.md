# PDD-022.1 – Temel Müşteriler Ekranı

ELEVORA Mobile projesinde yalnızca Müşteriler ekranının temel Flutter arayüzünü oluştur.



Paylaştığım görseli tasarım referansı olarak kullan.

## Yapılacak tek iş

Mevcut alt navigasyondaki Müşteriler sekmesine yeni ekranı bağla.



Ekranda aşağıdaki bileşenler bulunsun:

- Mevcut ELEVORA üst uygulama çubuğu.
- “Müşteriler” başlığı.
- “Görevlerinizle ilişkili müşterileri, binaları ve asansörleri görüntüleyin.” açıklaması.
- İki sütunlu dört istatistik kartı: Müşteriler, Asansörler, Aktif Görevler, Açık Arızalar.
- Müşteri arama alanı ve filtreleme ikonu.
- Tümü, Aktif Görevi Olanlar, Bakım Yaklaşanlar ve Arızası Olanlar sekmeleri.
- Müşteri listesinin yerleşim alanı.
- Müşteri bilgilerinin yetkili erişimine ilişkin bilgilendirme kartı.

Bu aşamada istatistik değerleri çizgi olarak gösterilsin. Arama ve filtreleme sonraki aşamalarda etkinleştirilsin.



Sahte müşteri kayıtları veya istatistikler oluşturma.



Mevcut lacivert ve turkuaz renk paletini, ortak bileşenleri ve beş sekmeli alt navigasyonu koru.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca müşteri ekranı, ilgili navigasyon satırları ve zorunlu ortak bileşenleri incele.
- Varsa ilgili AGENTS.md kurallarını uygula.
- Önceki PDD belgelerini topluca okuma.
- Backend ve veritabanına müdahale etme.
- API bağlantısı geliştirme.
- Müşteri detay ekranı oluşturma.
- Yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Analyze, build, Maven veya emülatör çalıştırma.
- Mevcut backend sürecine müdahale etme.
- Git commit veya push yapma.

Manuel kontrolleri kullanıcı gerçekleştirecektir.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Customers/022-01-customers-base-ui.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-022.2 aşamasına geçme.
