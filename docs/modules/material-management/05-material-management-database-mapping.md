# V7 veri eşlemesi

| İlişki | Bütünlük |
|---|---|
| malzeme_katalogu → kullanilan_malzemeler | Organizasyon ve katalog FK. Eski kullanım satırları nullable katalogla korunur. Miktar NUMERIC(12,3) ve birim kontrolü trigger ile desteklenir. |
| kullanilan_malzemeler → parca_degisimleri | Kullanım kimliği birincil anahtar. Ayrıntılar JSONB, miktar yalnız kullanımda. |
| kullanilan_malzemeler → parca_serileri | Fiziksel parça başına satır. Aktif seri için organizasyon, katalog ve normalize seri üzerinde kısmi benzersiz indeks. |
| parca_degisimleri → parca_fotograflari → saha_fotograflari | Görev, organizasyon ve taraf ile sınırlandırılır. Dosya depolaması paylaşılır. |
| gorevler → malzeme_ihtiyaclari | Görev başına çok sayıda ihtiyaç. |
| gorevler → gorev_malzeme_durumu | Tek satır, nullable seçim, sürüm, son kayıt. |
| gorevler → malzeme_gecmisi | Görev ve istek UUID birincil anahtar. Komut, aktör, kayıt kimliği ve zaman saklanır. |

Yerel katalog backend/scripts/pdd014-local-materials.sql ile oluşturulur. Flyway üretim verisi eklemez.
