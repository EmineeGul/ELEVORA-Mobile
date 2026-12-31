# PDD-028.2 – Mobil Refresh Token Tekrar Kullanım Koruması

Proje: C:\Mobil\ELEVORA Mobile



**Tek görev:** Mevcut mobil backend refresh token rotation mekanizmasına güvenli tekrar kullanım tespiti ekle.



Gereksinimler:

- Mevcut JWT, refresh token rotation ve veritabanı kilitleme altyapısını koru.
- Kullanılmış refresh tokenların yalnızca güvenli hash değerlerini ilişkili mobil oturumla birlikte takip et.
- Kullanılmış bir refresh token tekrar sunulduğunda ilgili mobil oturumu ve geçerli refresh token zincirini iptal et.
- İptal işleminin transaction rollback nedeniyle geri alınmasını engelle.
- İptal edilen oturuma ait access tokenların sonraki korumalı isteklerde reddedilmesini sağla.
- Bilinmeyen veya rastgele geçersiz tokenlar nedeniyle başka oturumları iptal etme.
- Eş zamanlı isteklerde atomik rotation ve mevcut kilitleme mekanizmasını koru.
- Diğer cihazlardaki bağımsız oturumları gereksiz yere iptal etme.
- Kullanılmış token geçmişi için güvenli saklama süresi ve temizleme yaklaşımı belirle.
- Gerekiyorsa sıradaki Flyway migration dosyasını oluştur.
- Tokenların açık değerlerini veritabanına veya loglara yazma.
- CRM Web V31 altyapısını değiştirme.
- Flutter tarafına müdahale etme.

**Token tasarrufu kuralları:**

- Yalnızca ilgili mobil backend dosyalarını ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build veya uygulama başlatma.
- Migration dosyasını canlı veritabanına uygulama.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver:

1. Yapılan geliştirme.
2. Tekrar kullanım tespiti ve oturum iptal davranışı.
3. Değiştirilen dosyalar ve migration.
4. Korunan güvenlik özellikleri.
5. Bekleyen doğrulamalar.

Bu görev tamamlandığında dur. Sonraki aşamaya geçme.
