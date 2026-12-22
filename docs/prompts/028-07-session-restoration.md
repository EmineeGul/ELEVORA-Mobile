# PDD-028.7 – Uygulama Yeniden Açıldığında Oturumun Korunması

Proje: C:\Mobil\ELEVORA Mobile



**Tek görev:** Flutter uygulaması tamamen kapatılıp yeniden açıldığında mevcut güvenli oturumun geri yüklenmesini sağla.



Gereksinimler:

- Uygulama başlangıcında önceki oturumun koşulsuz temizlenmesi davranışını kaldır.
- PDD-028.6 kapsamında güçlendirilen mevcut güvenli token saklama altyapısını kullan.
- Kayıtlı access ve refresh tokenları güvenli şekilde oku.
- Access token geçerliyse mevcut sunucu oturum ve kullanıcı doğrulama mekanizmasını kullan.
- Access token süresi dolmuşsa mevcut ortak refresh mekanizmasıyla yenile.
- Başarılı doğrulama sonrasında kullanıcıyı doğrudan yetkili ana ekrana yönlendir.
- Oturum kontrolü tamamlanana kadar mevcut başlangıç veya yükleme ekranını kullan. Giriş ekranının gereksiz yere görünüp kaybolmasını engelle.
- İnternet kesintisinde kayıtlı oturumu silme. Bağlantı uyarısı ve tekrar deneme seçeneği sun.
- Sunucu tarafından doğrulanamayan oturuma korumalı işlem yetkisi verme.
- Kesin oturum iptali, refresh token geçersizliği veya erişim reddinde güvenli çıkış yap.
- Eksik veya bozuk token kayıtlarında güvenli hata yönetimi uygula.
- İlk zorunlu parola değiştirme akışını koru.
- Oturum geri yüklenirken eş zamanlı refresh veya eski oturumun yeniden canlanmasına izin verme.
- PDD-028.4, 028.5 ve 028.6 davranışlarını koru.
- Mevcut ekran tasarımını ve navigasyon yapısını bozma.
- Arka plandan dönüş kontrolünü sonraki aşamaya bırak.
- Açık formların uygulama tamamen kapatıldıktan sonra geri yüklenmesini bu aşamada geliştirme.
- Backend ve CRM tarafını değiştirme.

**Token tasarrufu kuralları:**

- Yalnızca uygulama başlangıcı, auth provider, auth repository, güvenli depolama ve ilgili yönlendirme dosyalarını, geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver:

1. Yapılan geliştirme.
2. Oturum geri yükleme davranışı.
3. İnternet kesintisi ve geçersiz oturum davranışı.
4. Değiştirilen dosyalar.
5. Bekleyen doğrulamalar.

Görev tamamlandığında dur. Sonraki aşamaya geçme.
