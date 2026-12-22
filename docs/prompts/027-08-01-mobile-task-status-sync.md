# PDD-027.8.1 – Mobil Görev Durumlarının CRM ile Senkronizasyonu

Proje dizinleri:

- CRM: C:\crm Bitirme\CRM
- Mobil: C:\Mobil\ELEVORA Mobile

**Tek görev:** Mobil saha personelinin görev başlatma, ara verme ve devam etme işlemlerinin CRM web uygulamasına aktarılmasını sağla.



Gereksinimler:

- Mevcut mobil görev yaşam döngüsünü ve süre hesaplama altyapısını kullan.
- Görev kabul edilmeden başlatılamasın.
- Saha personeli "Görevi Başlat" butonuna bastığında başarılı mobil transaction sonrasında CRM'e durum güncellemesi gönder.
- Ara verme ve devam etme işlemlerinde aynı senkronizasyon mekanizmasını kullan.
- CRM'e görev kimliği, organizasyon kimliği, personel kimliği, işlem türü, işlem tarihi, güncel görev durumu ve mevcut çalışma süresi bilgilerini aktar.
- Mevcut servis tokenı altyapısını kullan.
- CRM görev detayında güncel görev durumu, başlama zamanı, ara verme ve devam etme geçmişi ile çalışma süresi görüntülensin.
- CRM yöneticisine görev başlatma, ara verme ve devam etme bildirimleri mevcut bildirim altyapısı üzerinden iletilsin.
- CRM görev listesi ve ilgili bakım planı ekranlarında ilişkili görev durumu güncellensin.
- Görev başlatıldığında bakım tamamlanmış olarak işaretlenmesin.
- CRM ekranları sayfa manuel yenilemesi gerektirmeden mevcut uygun veri yenileme mekanizmasıyla güncellensin. Mevcut mekanizma yoksa yalnızca ilgili ekranlarda 5 saniyelik kontrollü polling kullan.
- Polling ekran kapatıldığında durdurulsun ve çakışan istekler engellensin.
- Tenant, rol, görev sahipliği ve güncel personel kontrollerini koru.
- Mükerrer işlem ve bildirimleri engelle.
- Gecikmiş eski olayların daha yeni görev durumunu ezmesini engelle.
- CRM erişilemezse mobilde kaydedilen işlem kaybolmasın; senkronizasyon hatası açıkça kaydedilsin.
- Mevcut ekran tasarımlarını ve iş kurallarını koru.

**Kapsam dışı:**

- Taslak form içeriklerinin aktarılması.
- Fotoğraf, belge ve rapor aktarımı.
- Görevi bitirme ve yönetici onayı.
- Otomatik yeniden deneme altyapısı.
- Yeni WebSocket veya mesaj kuyruğu altyapısı.

**Token tasarrufu:**

- Yalnızca ilgili dosyaları ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring veya bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Çalışan süreçlere müdahale etme.
- Commit veya push yapma.

Promptu mevcut mobil PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa sonuç raporu ver.



Bu adım tamamlandığında dur.
