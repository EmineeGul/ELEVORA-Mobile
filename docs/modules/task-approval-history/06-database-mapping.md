# Veritabanı eşlemesi

Yeni tablo, indeks, kolon veya migration eklenmedi. V10 esas alınır.

| Tablo | Kullanım |
| --- | --- |
| gorevler | Organizasyon, atanan kişi, durum, tip, öncelik, kimlikler, çalışma süresi |
| kullanicilar, organizasyonlar | Teknisyen, değerlendiren, şirket ve saat dilimi |
| onay_islemleri | Gönderen, form_surumu, gonderim_icerigi, değerlendirme açıklaması ve zamanı |
| gorev_islem_gecmisi | Görev olayları ve revizyon başlangıçları |
| servis_raporlari | Güncel numara, sürüm, beyan ve kayıt zamanı |
| musteri_imzalari | Son kişisel teslim, imza durumu, geçersizlik ve girişim zamanı |
| bildirimler | Kullanıcıya ait okunmamış karar bildirimi |
| bakim_formlari, ariza_mudahale_formlari | Teknik güncelleme zamanı |
| malzeme_gecmisi | Kullanım, parça ve ihtiyaç olayları |

Geçmiş kontrol, malzeme, fotoğraf ve belge özeti gönderim kopyasından gelir. Dosya olayları mevcut görev geçmişinden okunur. Geçmiş raporu oluştururken güncel dosyalar ve malzemelerle birleştirme yapılmaz. Gönderim ve değerlendirme olaylarında onay kaydı önceliklidir.

Mevcut ix_gor_1, ix_gis_1, uq_ony_1, ix_bil_1, ix_bil_2 ve teslim sürümü anahtarı ilgili sorgular için mevcuttur. V11 önerisi için ölçüm ve ayrıca kullanıcı onayı gerekir.
