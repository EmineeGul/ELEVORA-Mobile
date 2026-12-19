# V10 veri eşlemeleri

V10 mevcut musteri_imzalari tablosunu genişletir. Önceki satırlar LEGACY olarak korunur. Yeni satırda durum açıkça verilir. Eski form, kullanıcı ve görev yabancı anahtarları korunur.

| Alanlar | Anlam |
| --- | --- |
| organizasyon_id, gorev_id, rapor_id | servis_raporlari üzerindeki bileşik anahtar |
| rapor_surumu, rapor_ozeti, rapor_kopyasi | İmzalanan veya girişim yapılan rapor sürümü, SHA-256 ve o anki JSONB içerik |
| kayit_surumu, bilgiler | Görev içindeki artan sürüm ve form alanları |
| beyan, beyan_surumu | İmzada gösterilen metin ve sürümü |
| girisim_zamani, teslim_zamani, imza_tarihi | Sunucu zamanları. İmzasız kayıtta yalnız girişim oluşur |
| gecersiz_nedeni, gecersiz_zamani | REPLACED veya REPORT_CHANGED ve işlem anı |

ux_imza_aktif görevde tek güncel satır, ux_imza_dosya tek imzalı dosya referansı ve ux_imza_tekrar organizasyon içinde tek imzalı dosya özeti sağlar. ix_imza_rapor rapor sürümünü arar. Geçmişteki imza da tekrar kontrolüne dahildir. Rapor değişince tetikleyici geçersizlik alanlarını günceller. Uygulama eski içerik kopyasını yeniden yazmaz.
