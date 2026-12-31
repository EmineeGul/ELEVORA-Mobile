# PDD-027.7.1 – Görev Bildirimi ve Görevi Kabul Etme

Proje dizinleri:

- CRM: C:\crm Bitirme\CRM
- Mobil: C:\Mobil\ELEVORA Mobile

**Tek görev:** CRM üzerinden atanan görevin mobil saha personeline bildirilmesini, personelin görevi kabul etmesini ve kabul bilgisinin CRM yöneticisine iletilmesini sağla.



Gereksinimler:

- CRM'den mobil backende başarılı görev aktarımı sonrasında ilgili saha personeline yeni görev bildirimi oluştur.
- Mevcut mobil bildirim merkezi altyapısını kullan.
- Bildirime tıklandığında ilgili görev detay ekranı açılsın.
- Görev detay ekranında uygun durumda "Görevi Kabul Et" butonu göster.
- Yalnızca görevin güncel atandığı saha personeli görevi kabul edebilsin.
- Görevin kabul tarihi ve kabul eden personel bilgisi kaydedilsin.
- Mevcut görev durumlarını incele. Kabul işlemini mevcut iş akışını bozmadan modelle.
- Görevi kabul etmek ile görevi başlatmak ayrı işlemler olsun. Kabul sırasında çalışma süresi başlamasın.
- Kabul bilgisi mevcut güvenli backend haberleşmesi üzerinden CRM'e aktarılsın.
- CRM yöneticisi görev detayında kabul durumunu ve kabul tarihini görebilsin.
- CRM yöneticisine mevcut bildirim altyapısı üzerinden görev kabul bildirimi gönder.
- Tekrarlanan istekler mükerrer kabul kaydı veya bildirim oluşturmasın.
- Personel değişikliği durumunda eski personelin kabul ve işlem yetkisini kaldır.
- Tenant, rol ve görev sahipliği kontrollerini koru.
- Başarısız senkronizasyonu başarılı gibi gösterme.
- Mevcut ekran tasarımlarını koru; yalnızca gerekli buton ve durum alanlarını ekle.
- Zorunlu olmadıkça yeni tablo oluşturma.

**Kapsam dışı:**

- Görev başlatma ve çalışma süresi senkronizasyonu.
- Taslak ve fotoğraf aktarımı.
- Yönetici onayı ve revizyon.
- FCM veya harici push bildirim altyapısı.

**Token tasarrufu kuralları:**

- Yalnızca ilgili dosyaları ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Çalışan süreçlere müdahale etme.
- Commit veya push yapma.

Promptu mevcut mobil PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa sonuç raporu ver. Değiştirilen dosyaları, endpointleri ve varsa eksikleri belirt.



Bu adım tamamlandığında dur.
