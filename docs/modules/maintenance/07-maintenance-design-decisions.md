# Bakım İşlemi tasarım kararları

Stitch referansındaki uzun form mevcut ELEVORA renkleri, kartları, uygulama çubuğu ve ortak beş sekme ile uygulandı. Kaydırılan alanın dışında kayıt düğmeleri bulunur. Kategoriler açılır kartlara ayrılır. Uygunsuzluk özeti maddeye geri bağlanır. Fotoğraf ve malzeme bölümleri mevcut kayıtların kısa özetini gösterir. Görev modelinde müşteri ve asansör adları ile planlanan süre bulunmadığı için kartta mevcut kimlik ve zaman bilgileri kullanılır.

Geçen süre sunucunun kaydettiği başlangıçtan hesaplanır. Teknisyen notları ve diğer serbest metin alanları için başlangıç sınırı 1000 karakterdir. Fotoğraf ekleme sonraki modül için belirtilir. Kanıt fotoğrafı özeti görev kapsamındadır. Fotoğraf ile tekil kontrol maddesi arasında mevcut şemada bağ bulunmaz.

Onaylanan dört karar uygulama tasarımına şu şekilde yansır.

1. Atanmış listeler yüklenir. Liste yoksa boş durum ve engellenmiş özet eylemi gösterilir. Otomatik atama veya teknisyen şablon düzenleme işlemi bulunmaz. Manuel atama yetkisi şirkete aittir. Yerel örnek görev Flyway dışında, açıkça çağrılan ve veritabanı hedefi denetlenen betikle üretilir.
2. Uygulanamaz izni PostgreSQL boolean alanıdır ve varsayılanı false değeridir. Backend, hem madde kapsamını hem de izni denetler. Zorunlu gerekçe olmadan madde geçerli ilerlemeye sayılmaz.
3. Kritik bulgunun giderilmesi açıklama ve teknisyenin yeniden kontrol teyidiyle belgelenir. Giderilmemiş kritik bulgular ve bilinen güvenli kullanım engelleri Kullanıma uygun değil değerlendirmesini gerektirir. Kritik olmayan, giderilmemiş ve engelleyici olmadığı belirtilen bulgular Ek müdahale gerekli seçeneğine izin verir. Birden fazla bulguda en kısıtlayıcı değerlendirme uygulanır. Yerel şemada teknik sınıflandırma tablosu bulunmadığından güvenli kullanım etkisi açık teknisyen girdisiyle kaydedilir. Girdi eksikse özet doğrulaması bekler. Değerlendirme otomatik seçilmez. Önceki bulgu değerleri geçmişe eklenir. Giderilmemiş kritik bulgu gerekli açıklamalarla özet doğrulamasını geçebilir.
4. Formun CRM bakım kimliği V4 ile nullable yapılır. Yerel form kimliği korunur ve sahte bakım kimliği oluşturulmaz. Yerel fixture yalnızca mevcut görev tablosunun zorunlu görev referansı için ayrılmış negatif test değeri kullanır. CRM web uygulamasına veya CRM veritabanına bağlantı eklenmez.

Yerel taslak JSONB yapısı mevcut form revizyonu ve tipli FK'leri korur. Optimistic locking, gönderim revizyon numarası yerine ayrı sürüm kullanır. Özet aşaması salt okunur hazır olma sonucuyla bırakılır. Ayrıntılı fotoğraf ve malzeme yönetimi, imza, yönetici onayı, PDF ve çevrimdışı senkronizasyon sonraki aşamalara aittir.

- [Kullanıcı kararlarının tam metni](../../prompts/011-A-maintenance-business-rule-decisions.md)
