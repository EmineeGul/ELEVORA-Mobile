# PDD-028.4 – Eş Zamanlı Token Yenileme ve Gecikmiş 401 Kontrolü

Proje: C:\Mobil\ELEVORA Mobile



**Tek görev:** Flutter tarafındaki mevcut otomatik token yenileme mekanizmasını eş zamanlı istekler ve gecikmiş 401 yanıtlarına karşı güvenli hale getir.



Gereksinimler:

- Mevcut ortak refresh mekanizmasını yeniden kullan.
- Birden fazla istek aynı anda 401 aldığında yalnızca bir refresh isteği gönder.
- Diğer isteklerin devam eden yenileme işlemini beklemesini sağla.
- Gecikmiş 401 yanıtlarında isteğin kullandığı access token ile güncel access tokenı karşılaştır.
- Token zaten yenilenmişse tekrar refresh yapmadan güncel tokenla isteği yeniden gönder.
- Her başarısız isteğin en fazla bir kez otomatik tekrar edilmesini sağla.
- Sonsuz yenileme ve tekrar döngülerini engelle.
- Refresh token rotation sırasında eski refresh tokenın istemci kaynaklı eş zamanlı isteklerle tekrar kullanılmasını engelle.
- Oturum kapatıldıktan veya kullanıcı değiştikten sonra gecikmiş refresh yanıtının eski oturumu geri yüklemesini engelle.
- Başarılı token yenilemesinde ekranları ve açık formları sıfırlama.
- Mevcut CRM kimlik doğrulama entegrasyonunu koru.
- Backend ve CRM tarafını değiştirme.
- İnternet kesintisi ve kapsamlı 401/403 hata yönetimini sonraki aşamaya bırak.

**Token tasarrufu kuralları:**

- Yalnızca ilgili Flutter HTTP istemcisi, auth repository, token ve oturum yönetimi dosyalarını ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Önceki PDD belgelerini topluca okuma.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa sonuç raporu ver:

1. Yapılan geliştirme.
2. Eş zamanlı yenileme davranışı.
3. Gecikmiş 401 ve eski oturum koruması.
4. Değiştirilen dosyalar.
5. Bekleyen doğrulamalar.

Görev tamamlandığında dur. Sonraki aşamaya geçme.
