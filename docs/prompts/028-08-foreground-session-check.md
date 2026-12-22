# PDD-028.8 – Arka Plandan Dönüşte Oturum Kontrolü

Proje: C:\Mobil\ELEVORA Mobile



**Tek görev:** Flutter uygulaması arka plandan tekrar ön plana geldiğinde mevcut oturumun güvenli şekilde kontrol edilmesini sağla.



Gereksinimler:

- Mevcut Flutter uygulama yaşam döngüsü altyapısını kullan.
- Uygulama ön plana döndüğünde mevcut oturumun geçerliliğini kontrol et.
- Access token süresi dolmuşsa mevcut ortak refresh mekanizmasını kullan.
- Token geçerli olsa bile mevcut sunucu oturum ve CRM erişim doğrulamasını gerçekleştir.
- Art arda gerçekleşen lifecycle olaylarında gereksiz ve eş zamanlı doğrulama isteklerini engelle.
- Başarılı doğrulamada mevcut ekranı, navigasyonu ve açık form bilgilerini koru.
- İnternet kesintisi veya geçici sunucu hatasında tokenları silme ve kullanıcıyı giriş ekranına yönlendirme.
- Doğrulanamayan oturumla korumalı sunucu işlemlerine izin verme.
- Kesin oturum iptali veya erişim reddinde mevcut güvenli çıkış mekanizmasını kullan.
- Oturum kapatıldıktan veya kullanıcı değiştikten sonra gecikmiş doğrulama yanıtlarının eski oturumu geri yüklemesini engelle.
- Lifecycle dinleyicilerinin gereksiz çoğalmasını ve bellek sızıntısını engelle.
- PDD-028.4 ile PDD-028.7 arasındaki mevcut geliştirmeleri koru.
- İkinci bir refresh veya oturum yönetim sistemi oluşturma.
- Form taslaklarının kalıcı saklanmasını sonraki aşamaya bırak.
- Backend ve CRM tarafını değiştirme.

**Token tasarrufu kuralları:**

- Yalnızca ilgili lifecycle, main.dart, auth provider ve auth repository dosyalarını, geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver:

1. Yapılan geliştirme.
2. Arka plandan dönüş davranışı.
3. Bağlantı kesintisi ve oturum iptali davranışı.
4. Değiştirilen dosyalar.
5. Bekleyen doğrulamalar.

Görev tamamlandığında dur. Sonraki aşamaya geçme.
