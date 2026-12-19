# Geçmiş rapor ve PDF üretimi

## Kaynak ve sürüm

Seçili onay_islemleri.id, organizasyon, görev, gönderen ve güncel atanan kullanıcıyla doğrulanır. gonderim_icerigi içindeki task, serviceReport, draft, categories, materials ve assessment okunur. Teslim durumu gönderim anına aittir. Yönetici kararı ilgili gönderimin değerlendirme kaydından alınır. Şirket ve yetkili görünen adları mevcut kurum ve kullanıcı kayıtlarına dayanır.

Geçmiş çıktı güncel taslakla doldurulmaz. Rapor kopyası bulunmadığında liste bunu bildirir. Yanlış görev kimliği veya bulunmayan sürüm 404 verir. Görsel bileşenler PDD-018 ReportSections ön izlemesini salt okunur kullanır.

## PDF

ReportPdf, PDFBox 3.0.5 ile isteğe özel A4 belge üretir. [Noto Sans](https://github.com/notofonts/noto-fonts/tree/main/hinted/ttf/NotoSans) Regular ve Bold [SIL OFL 1.1](../../../backend/src/main/resources/fonts/LICENSE) ile paketlenmiştir. Fontlar gömülür. Satırlar yazı genişliğine göre bölünür. Her sayfada gönderim kimliği, karar ve sayfa numarası bulunur. En çok 300 sayfa ve 8 MiB kabul edilir.

PDF üzerinde rapor ve gönderim sürümü, kayıt, üretim ve değerlendirme zamanı ayrıdır. Müşteri imzası durumu yazılır. İmza resmi ve dosya konumu eklenmez. Çıktı resmi asansör uygunluk belgesi değildir.

Mobil istek ekrandaki decision değerini gönderir. Karar değişmişse 409 döner. Yenilendikten sonraki istek yeni karar başlıklı ve farklı adlı bir belge oluşturur. Eski indirme değiştirilmez. Sunucuda PDF arşivi tutulmadığı için eski karar aşamasının birebir PDF dosyası yeniden üretilemez.

## Cihaza kaydetme

ApiClient PDF yanıtını sınırlı bellekte toplar. Eksik, geçersiz veya beklenmeyen yanıt reddedilir. FilePicker.saveFile kullanıcıya konum seçtirir. Yalnızca URI dönünce başarı gösterilir. İptalde bildirim verilmez. Kayıttan sonraki paylaşım ve silme cihaz kullanıcısının denetimindedir.
