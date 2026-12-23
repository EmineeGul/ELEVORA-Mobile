# PDD-030.2 – CRM Bakım Görevi Kontrol Listesi Entegrasyonunun Düzeltilmesi

Mobil proje: C:\Mobil\ELEVORA Mobile



CRM projesi: C:\crm Bitirme\CRM



**Sorun:** CRM Web üzerinden atanan bakım görevi mobil uygulamada kabul ediliyor ve başlatılıyor. Ancak İşlem Özeti ve Rapor ekranında "Bu bakım görevine henüz kontrol listesi atanmamıştır." uyarısı nedeniyle görev tamamlanamıyor.



**Tek görev:** Bakım kontrol listesinin eksik olmasının gerçek nedenini tespit et ve mevcut kontrol listesi altyapısını kullanarak sorunu gider.



Gereksinimler:

- CRM bakım görevi oluşturma ve mobil görev aktarım mekanizmasını incele.
- Mevcut kontrol listesi şablonlarının nerede tanımlandığını belirle.
- Bakım görevi atandığında ilgili kontrol listesinin mobil göreve neden bağlanmadığını tespit et.
- Mevcut bakım kontrol listesi altyapısını yeniden kullan.
- Kontrol listesi CRM'de seçiliyorsa doğru şablon ve maddelerin mobil göreve aktarılmasını sağla.
- Mevcut atanmış görevlerin güvenli şekilde eksik kontrol listesine kavuşmasını değerlendir.
- Gerçek kontrol listesi bulunmadığında sahte maddeler üretme. Gerekli işletme kararı varsa sor ve dur.
- Mükerrer kontrol listesi veya cevap kaydı oluşturma.
- Kontrol listesi cevaplarının mevcut taslak ve otomatik CRM aktarımıyla uyumlu çalışmasını sağla.
- Rapor doğrulama ekranındaki Tamamla bağlantılarının ilgili eksik alanlara yönlendirdiğini kontrol et.
- Zorunlu teknik kontrolleri, teknisyen beyanını ve rapor doğrulamasını devre dışı bırakma.
- Personel, organizasyon ve görev izolasyonunu koru.
- PDD-028 güvenli oturum yönetimini ve PDD-030.1 otomatik taslak kaydetme mekanizmasını bozma.
- Fotoğraf, belge ve müşteri imzası entegrasyonuna bu aşamada müdahale etme.

Token tasarrufu kuralları:

- Yalnızca ilgili görev aktarımı, bakım kontrol listesi ve rapor doğrulama dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test, build veya analyze çalıştırma.
- Mevcut veritabanı kayıtlarını izinsiz değiştirme.
- Commit veya push yapma.

Promptu PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver. Gerçek nedeni, yapılan düzeltmeyi, mevcut görevlerin durumunu, değiştirilen dosyaları ve bekleyen doğrulamaları belirt.



Görev tamamlandığında dur.
