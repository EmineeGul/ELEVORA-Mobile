# PDD-027.4.3-R01 – Yerel Geliştirme Ortamının Sadeleştirilmesi

Proje dizinleri:

- CRM: C:\crm Bitirme\CRM
- Mobil: C:\Mobil\ELEVORA Mobile

**Tek görev:** CRM ve mobil projelerinin yerel geliştirme ortamında kısa, standart komutlarla başlatılabilmesini sağla.



Hedef:

- CRM backend: `mvn spring-boot:run`
- CRM frontend: `npm.cmd run dev`
- Mobil backend: `mvn spring-boot:run`
- Mobil frontend: `flutter run`

Gereksinimler:

- Her çalıştırmada manuel servis tokenı veya ortam değişkeni tanımlama zorunluluğunu kaldır.
- İki backend arasındaki ortak servis tokenını güvenli, Git tarafından izlenmeyen kalıcı yerel yapılandırma üzerinden yönet.
- CRM backend 8081, mobil backend 8082 portunda çalışmaya devam etsin.
- Mobil backend yerel geliştirmede CRM kimlik sağlayıcısını kullansın.
- Flutter uygulamasının hem Android emülatörde hem USB ile bağlı gerçek Android telefonda çalışabilmesini sağla.
- Emülatör ve gerçek telefon için API adresi seçimini ve ADB Reverse işlemini mümkünse otomatikleştir.
- Standart `flutter run` ile tam otomasyon teknik olarak mümkün değilse yalnızca tek kısa başlatma komutu gerektiren yerel script oluştur.
- Android HTTP erişimini yalnızca debug geliştirme ortamında gerekli yerel adreslerle sınırla.
- Üretim ortamındaki HTTPS, JWT, servis tokenı, rol ve tenant güvenliğini koru.
- Mevcut veritabanlarını, iş mantığını ve ekran tasarımlarını değiştirme.
- Gerçek tokenları Git'e ekleme veya raporda gösterme.

**Token tasarrufu kuralları:**

- Yalnızca ilgili yapılandırma dosyalarını ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test, build, analyze veya uygulama başlatma işlemi yapma.
- Çalışan süreçleri durdurma.
- Commit veya push yapma.

Bu promptu mobil projenin mevcut PDD prompt arşivine kaydet ve README indeksini güncelle.



İşlem sonunda en fazla 5 maddelik kısa rapor ver. Her iki projenin başlatma komutlarını, değiştirilen dosyaları ve varsa otomatikleştirilemeyen işlemleri belirt.



Bu görev tamamlandığında dur.
