# PDD-028.3 – CRM Oturum İptali ve Parola Sürümü Kontrolü

Proje: C:\Mobil\ELEVORA Mobile



Referans CRM: C:\crm Bitirme\CRM



**Tek görev:** CRM kaynaklı oturum iptali ve parola değişikliklerinin mevcut mobil oturumlara güvenli şekilde yansımasını sağla.



Gereksinimler:

- CRM Web V31 içerisindeki mevcut kullanıcı parola sürümü ve organizasyon oturum sürümü mekanizmalarını yeniden kullan.
- Mevcut CRM login ve access endpointlerinin sürüm bilgilerini incele; eksikse yalnızca gerekli alanları ekle.
- Doğrulanmış CRM sürüm bilgilerini her mobil oturum için ayrı sakla.
- Yeni mobil girişin eski oturumların kayıtlı sürümlerini değiştirmesini engelle.
- CRM parola veya oturum sürümü değiştiğinde ilgili eski mobil oturumları geçersiz kıl.
- Personel pasife alındığında, mobil erişimi kapatıldığında veya şirket erişimi iptal edildiğinde mevcut mobil oturumların yetkili işlemlerini engelle.
- Access token ve refresh token kontrollerinde mevcut güvenlik altyapısını kullan.
- İptal işlemlerinin transaction rollback nedeniyle geri alınmasını engelle.
- CRM bağlantı hatası ile kesin yetki iptalini birbirinden ayır. Geçici bağlantı hatasında oturumu kalıcı olarak iptal etme; doğrulanamayan korumalı işlemlere izin verme.
- İlk zorunlu parola değiştirme akışını bozma.
- Mevcut yerel kimlik sağlayıcısının davranışını koru.
- Gerekiyorsa sıradaki Flyway migration dosyasını oluştur. Mevcut oturumların eksik sürüm bilgilerini güncel sürümle körlemesine eşleştirme.
- CRM Web V31 oturum mimarisini değiştirme.
- Flutter tarafına müdahale etme.

**Token tasarrufu kuralları:**

- Yalnızca ilgili kimlik doğrulama, CRM istemcisi ve oturum dosyalarını, geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build veya uygulama başlatma.
- Migration uygulama.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa sonuç raporu ver. Yapılan geliştirmeyi, oturum iptal davranışını, değiştirilen dosyaları ve bekleyen doğrulamaları belirt.



Bu görev tamamlandığında dur. Sonraki aşamaya geçme.
