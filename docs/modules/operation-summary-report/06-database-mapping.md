# V9 veri eşlemesi

[V9 SQL](../../../backend/src/main/resources/db/migration/V9__operation_summary_and_service_report.sql) bir sequence, tablo ve hazırlayan kullanıcı indeksi ekler. Önceki migration dosyaları korunur. Eski görevler için otomatik rapor oluşturulmaz.

| Kaynak | Veri |
|---|---|
| gorevler ve gorev_islem_gecmisi | Görev, atama, çalışma aralığı ve molalar |
| bakim_formlari, ariza_mudahale_formlari | mobil_taslak, takip, değerlendirme ve teknik sürüm |
| kontrol_listeleri ve kontrol_listesi_maddeleri | Teknik maddeler ve kanıt gereksinimleri |
| gorev_dosyalari | Aktif dosya üst verileri |
| kullanilan_malzemeler, parca_degisimleri, malzeme_ihtiyaclari | Kullanım, seri ve ihtiyaç |
| servis_raporlari | Güncel rapor |
| onay_islemleri.gonderim_icerigi | Her gönderimin değişmez JSONB içeriği |

[Veri sözlüğü](../../database/03-data-dictionary.md) ve [ER diyagramı](../../database/05-database-erd.md)
