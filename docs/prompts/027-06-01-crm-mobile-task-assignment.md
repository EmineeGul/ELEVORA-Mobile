# PDD-027.6.1 – CRM'den Mobil Backende Görev Atama

Proje dizinleri:

- CRM: C:\crm Bitirme\CRM
- Mobil: C:\Mobil\ELEVORA Mobile

**Tek görev:** CRM web uygulamasında yönetici tarafından saha personeline atanan görevin mobil backend veritabanına güvenli şekilde aktarılmasını sağla.



Gereksinimler:

- CRM'deki mevcut görev atama işlemini kullan.
- Yeni görev atandığında başarılı CRM transaction sonrasında mobil backende aktarım başlat.
- Mevcut servis tokenı altyapısını kullanarak güvenli dahili görev aktarım endpointi oluştur.
- CRM görev kimliği, organizasyon kimliği, saha personeli kimliği, müşteri kimliği, asansör kimliği, görev türü, öncelik, açıklama ve mevcut planlanan tarih bilgilerini aktar.
- CRM ve mobil kimlik eşleştirme altyapısını kullan.
- Saha personeli henüz mobil uygulamaya giriş yapmamışsa doğrulanmış CRM kimliği üzerinden güvenli eşleştirme yapılabilmesini sağla.
- Görev mobilde ATANDI durumunda oluşturulsun. Mevcut enum karşılığını kullan.
- Aktarılan görev mevcut mobil görev listeleme API'sinde ilgili saha personeline görünebilsin.
- Aynı CRM görevinin tekrar aktarılması mükerrer görev oluşturmasın.
- Şirketler arası görev aktarımını engelle.
- Mobil backend erişilemezse CRM görev kaydı kaybolmasın. Başarısız aktarımı açıkça kaydet; başarılı gibi gösterme.
- Mevcut veritabanı ve entegrasyon altyapısını mümkün olduğunca yeniden kullan.
- Zorunlu olmadıkça yeni tablo oluşturma.

**Kapsam dışı:**

- Bildirim gönderimi.
- Görev başlatma ve durum senkronizasyonu.
- Taslak, fotoğraf ve rapor aktarımı.
- Otomatik yeniden deneme mekanizması.
- Frontend tasarım değişiklikleri.

**Token tasarrufu:**

- Sadece ilgili dosyaları ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring ve yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Çalışan süreçlere müdahale etme.
- Commit veya push yapma.

Promptu mevcut mobil PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik sonuç raporu ver. Endpointleri, değiştirilen dosyaları ve eksik kalan noktaları belirt.



Bu adım tamamlandığında dur.
