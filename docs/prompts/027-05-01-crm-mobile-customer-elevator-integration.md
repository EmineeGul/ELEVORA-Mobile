# PDD-027.5.1 – CRM ve Mobil Müşteri/Asansör Veri Entegrasyonu

Proje dizinleri:

- CRM: C:\crm Bitirme\CRM
- Mobil: C:\Mobil\ELEVORA Mobile

**Tek görev:** CRM üzerinden atanacak görevlerde kullanılacak müşteri, bina ve asansör bilgilerinin mobil backend tarafından güvenli şekilde alınabilmesi için gerekli backend entegrasyonunu oluştur.



Gereksinimler:

- CRM, müşteri, bina ve asansör ana verilerinin sahibi olarak kalmalıdır.
- Mevcut CRM ve mobil veritabanları ayrı kalmalıdır.
- Mevcut servis tokenı güvenlik altyapısını kullan.
- CRM tarafında gerekli dahili veri erişim endpointini oluştur veya mevcut uygun endpointi yeniden kullan.
- Mobil backend tarafında gerekli CRM istemci metodunu oluştur.
- CRM müşteri, bina, asansör ve organizasyon kimliklerini doğru ilişkilendir.
- Tenant izolasyonunu kesinlikle koru.
- Mobil saha personeline yalnızca kendisine atanmış görevlerle ilişkili müşteri ve asansör verileri sunulabilmelidir.
- Yetkisiz veri erişimine ve şirketler arası veri sızıntısına izin verme.
- Sahte veri veya hardcoded müşteri bilgisi kullanma.
- Gereksiz tablo ve veri kopyaları oluşturma.
- Mevcut mobil kimlik eşleştirme altyapısını koru.

**Kapsam dışı:**

- Görev atama mekanizması.
- Bildirim gönderimi.
- Görev durum senkronizasyonu.
- Taslak aktarımı.
- Frontend değişiklikleri.

**Token tasarrufu kuralları:**

- Yalnızca ilgili dosyaları ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Önceki PDD belgelerinin tamamını okuma.
- Gereksiz refactoring yapma.
- Yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Çalışan süreçlere müdahale etme.
- Commit veya push yapma.

Promptu mevcut mobil PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa sonuç raporu ver. Oluşturulan endpointleri, değiştirilen dosyaları ve varsa eksik kalan noktaları belirt.



Bu adım tamamlandığında dur.
