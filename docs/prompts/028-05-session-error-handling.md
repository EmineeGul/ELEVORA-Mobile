# PDD-028.5 – İnternet Kesintisi ve 401/403 Hata Yönetimi

Proje: C:\Mobil\ELEVORA Mobile



**Tek görev:** Flutter oturum yönetiminde geçici bağlantı hataları ile kesin oturum geçersizliğini birbirinden ayır.



Gereksinimler:

- auth_repository.dart içerisindeki \_rotateTokens() metodunun bütün hatalarda oturumu temizleme davranışını düzelt.
- İnternet kesintisi, timeout, DNS, bağlantı ve geçici sunucu hatalarında mevcut tokenları ve oturum bilgilerini silme.
- CRM kaynaklı geçici erişim doğrulama hatalarında kullanıcıyı giriş ekranına yönlendirme.
- Kesin refresh token geçersizliği, süresinin dolması, oturum iptali veya kullanıcı erişiminin kaldırılması durumlarında güvenli oturum sonlandırması uygula.
- Normal 401 yanıtlarında mevcut otomatik token yenileme mekanizmasını kullan.
- Normal yetki yetersizliği kaynaklı 403 yanıtlarında oturumu kapatma veya gereksiz refresh başlatma.
- Hata ayrımında mevcut backend hata kodlarını kullan; yalnızca HTTP durum koduna dayanarak kesin oturum iptali kararı verme.
- Refresh isteğinin sunucuya ulaşıp yanıtının kaybolduğu belirsiz durumlarda eski refresh tokenı kontrolsüz şekilde tekrar gönderme. Güvenli çözüm mevcut sözleşmeyle mümkün değilse bu sınırı raporla.
- Bağlantı hatalarında kullanıcıya anlaşılır Türkçe hata mesajı göster.
- Geçici hatalarda açık ekranları ve girilmiş form bilgilerini koru.
- Bağlantı kesintisini güvenlik kontrollerini atlamak için kullanma.
- PDD-028.4 eş zamanlı yenileme ve eski oturum korumasını bozma.
- Backend ve CRM tarafını değiştirme.
- Tam çevrimdışı çalışma veya veri senkronizasyon sistemi geliştirme.

**Token tasarrufu kuralları:**

- Yalnızca ilgili auth repository, auth provider, HTTP istemcisi ve hata yönetimi dosyalarını, geçerli AGENTS.md dosyalarını incele.
- Gerekirse backend hata sözleşmesinin yalnızca ilgili bölümünü oku.
- Tüm repoyu tarama.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver:

1. Yapılan geliştirme.
2. Bağlantı kesintisinde oturum davranışı.
3. 401/403 ve kesin oturum iptali davranışı.
4. Değiştirilen dosyalar.
5. Bekleyen doğrulamalar ve teknik sınırlamalar.

Görev tamamlandığında dur. Sonraki aşamaya geçme.
