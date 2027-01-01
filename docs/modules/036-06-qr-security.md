# PDD-036.06 – QR güvenliği · PARTIAL

CRM Web, QR görselini cihaz kimliğiyle eşleştirir. Çözümleme isteğinin metin çıktısı kod içermez. Yönetici dışındaki Web kullanıcılarında açık görevin müşterisi de eşleşmelidir.

Mobil CRM sorgusunda aktif görevler görev türü ve numarasıyla eşleştirilir. İç sözleşmede activeNumbers yerine activeTaskKeys kullanılır. CRM ve mobil backend birlikte dağıtılmalıdır. Sürüm uyuşmazlığında erişim kapanır. Mobil API bakım geçmişinde yalnız numara ve tamamlanma zamanı döner.

Biçim hatası 400, geçersiz mobil oturum 401, rol engeli 403, bulunamayan veya kapsam dışı cihaz 404, iç servis kimlik hatası 503 döner. Mobil yanıt öncesi oturum süresi, iptal ve CRM sürümleri yeniden denetlenir. QR salt okunur. Görev detayına geçiş mevcut işlem yetkilerini değiştirmez.

Flutter aynı anda tek çözümleme yürütür. Arka planda kimlik ve tekrar deneme kodu temizlenir, eski yanıt yok sayılır. Kamera açma ve kapama sıralıdır. İzin reddinde ayarlar ve yeniden tarama yönlendirmesi korunur.

Statik inceleme yapıldı. Manuel doğrulamada farklı organizasyon, kaldırılan atama, iptal edilen oturum, geçersiz servis kimliği, silinen cihaz, değiştirilmiş kod, hızlı tekrar, ağ kaybı, izin reddi, arka plan dönüşü ve yetkisiz görev işlemleri kontrol edilmeli. Başka geçerli bir etiketin fiziksel olarak yapıştırıldığı UUID üzerinden ayırt edilemez.
