# Çalışma süresi

WorkTimer sunucunun Clock değerini kullanır. Çalışırken birikmiş milisaniyeye negatif olmayan aktif aralık eklenir. Ara ve gönderim görev kilidi altında toplamı kaydeder, aktif başlangıcı temizler. Devam ve revizyon yeni aralık açar. İlk başlangıç korunur. V8 öncesi aktif görevde birikmiş süre boşsa ilk başlangıç kullanılır. Kaydedilmemiş eski molalar çıkarılamaz.

Flutter son sunucu değerini Stopwatch ile ilerletir. Görünmeyen veya durmuş sayaçta periyodik yenileme yapılmaz. Ekran kapatılınca timer iptal edilir. Yeniden açılışta süre sunucudan okunur.
