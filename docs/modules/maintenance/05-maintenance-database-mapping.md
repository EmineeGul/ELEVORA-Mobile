# Bakım İşlemi veritabanı eşlemesi

| Tablo | PDD-011 kullanımı |
| --- | --- |
| gorevler | Görev türü, şirket, atama, başlangıç anı ve güncel durum |
| bakim_formlari | Formun göreve ve şirkete bağlı yerel kimliği, JSONB taslağı, yazma sürümü, kayıt zamanı |
| kontrol_listeleri ve kontrol_listesi_maddeleri | Göreve atanmış kategori ve sıralı maddeler, zorunluluk ve Uygulanamaz izni |
| kontrol_listesi_cevaplari | Madde başına güncel JSON skaler sonuç ve JSONB bakım ayrıntıları |
| gorev_islem_gecmisi | Uygunsuzluk değişikliklerinden önceki değerlerin eklemeli kaydı |
| saha_fotograflari ve kullanilan_malzemeler | Göreve bağlı gerçek kayıtların salt okunur özeti |

Flyway V4, nullable CRM bakım kimliği, varsayılanı false olan madde izni ve taslak/açıklama saklama sütunlarını ekler. Görevin kilitlenmesi ve mevcut organizasyon, görev ve form revizyonu eşsizliği ilk formun tekrarlanmasını önler. Önceki migration, FK ve UNIQUE tanımları korunur.

Formun revizyon numarası imza ve onay ilişkileri için saklanır. Taslak yazma sürümü her kayıtla artan ayrı bir sayıdır. Cevaplar form taslağıyla birlikte saklanır. Görev detayının mevcut ilerleme okumaları için geçerli cevaplar kontrol cevapları tablosuna aynı transaction'da yansıtılır.

- [ERD](../../database/05-database-erd.md)
- [Veri sözlüğü](../../database/03-data-dictionary.md)
- [Migration doğrulaması](../../database/12-migration-validation.md)
