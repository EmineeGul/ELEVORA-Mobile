# PDD-028.1 – Mevcut Mobil Oturum Altyapısının İncelenmesi

Proje: C:\Mobil\ELEVORA Mobile



Referans CRM: C:\crm Bitirme\CRM



**Tek görev:** Mevcut mobil oturum yönetimini incele ve güvenli oturum yönetimi için eksik kalan noktaları belirle.



Mobil tarafta yalnızca ilgili kimlik doğrulama, token saklama, HTTP istemcisi ve oturum yönetimi dosyalarını incele.



Kontrol edilecek konular:

- Flutter Secure Storage kullanımı.
- Access ve refresh token yaşam döngüsü.
- Refresh token rotation ve tekrar kullanım koruması.
- Otomatik token yenileme ve eş zamanlı refresh istekleri.
- 401/403 hata yönetimi.
- İnternet kesintisinde oturum davranışı.
- Uygulamanın arka plana alınması ve yeniden açılması.
- Oturum yenilenirken açık form bilgilerinin korunması.
- Oturum iptali ve CRM kullanıcı erişim kontrolleri.
- CRM kimlik sağlayıcısı ile mobil JWT oturumlarının ilişkisi.

CRM Web tarafında tamamlanan V31 oturum altyapısıyla yalnızca gerekli entegrasyon noktalarını karşılaştır.



Mobil backendin kendi JWT ve refresh token altyapısını dikkate al. Gereksiz ikinci bir token yenileme sistemi oluşturma.



Her kontrolü TAMAM, KISMİ, EKSİK veya DOĞRULANAMADI olarak sınıflandır.



**Token tasarrufu kuralları:**

- Yalnızca doğrudan ilgili dosyaları ve geçerli AGENTS.md dosyalarını oku.
- Tüm repoyu tarama.
- Önceki PDD belgelerini topluca okuma.
- Uygulama kodunu değiştirme.
- Test, build veya analyze çalıştırma.
- Uygulamaları başlatma.
- Veritabanını değiştirme.
- Commit veya push yapma.
- Token ve şifre değerlerini raporda gösterme.

Bu promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



Kısa bir durum tablosu, tespit edilen eksikler ve önerilen tek sonraki geliştirme adımını raporla.



İnceleme tamamlandığında dur. Kod geliştirmeye başlama.
