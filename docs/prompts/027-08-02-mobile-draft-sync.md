# PDD-027.8.2 – Mobil Taslak Kayıtlarının CRM ile Senkronizasyonu

Proje dizinleri:

- CRM: C:\crm Bitirme\CRM
- Mobil: C:\Mobil\ELEVORA Mobile

**Tek görev:** Saha personelinin mobil uygulamada yaptığı her başarılı taslak kaydının CRM web uygulamasında yönetici tarafından görüntülenmesini sağla.



Gereksinimler:

- Mevcut mobil bakım, arıza ve servis formu taslak kaydetme altyapısını kullan.
- Her başarılı taslak kaydetme transaction'ı sonrasında CRM'e güncel taslak verilerini aktar.
- Mevcut güvenli backend haberleşmesini ve servis tokenı altyapısını kullan.
- CRM'e görev, organizasyon ve personel kimliklerini, taslak sürümünü ve son kayıt zamanını aktar.
- Bakım formu bilgilerini, kontrol listesi cevaplarını, yapılan işlemleri, teknik açıklamaları, saha notlarını ve arıza müdahale bilgilerini aktar.
- Doldurulan ve toplam kontrol maddesi sayılarını göster.
- CRM görev detayında "Saha Personeli İşlem Bilgileri" bölümü oluştur veya mevcut uygun bölümü kullan.
- Yönetici yapılan işlemleri, güncel form bilgilerini ve son taslak kayıt zamanını salt okunur şekilde görebilsin.
- Önceki aşamada oluşturulan kontrollü 5 saniyelik yenileme mekanizmasını yeniden kullan.
- Her taslak kaydında CRM ekranındaki bilgiler manuel sayfa yenilemesi gerektirmeden güncellensin.
- Yeni taslak sürümü eski sürümün üzerine güvenli şekilde işlensin.
- Gecikmiş eski kayıtlar güncel verileri ezmesin.
- Mükerrer kayıtları engelle.
- Tenant, rol, görev sahipliği ve güncel personel kontrollerini koru.
- CRM erişilemezse mobilde kaydedilen taslak kaybolmasın. Aktarım hatasını mevcut entegrasyon kayıtlarına yaz.
- Taslak kaydetme işlemi görevi tamamlamasın veya yönetici onayına göndermesin.
- Mevcut ekran tasarımlarını koru.
- Zorunlu olmadıkça yeni tablo oluşturma.

**Kapsam dışı:**

- Fotoğraf ve belge dosyalarının aktarılması.
- Malzeme ve parça kayıtlarının aktarılması.
- Müşteri imzası ve servis raporu aktarımı.
- Görev tamamlama ve yönetici onayı.
- Otomatik yeniden deneme mekanizması.
- Yeni WebSocket altyapısı.

**Token tasarrufu kuralları:**

- Yalnızca ilgili dosyaları ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Önceki PDD belgelerini topluca okuma.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Çalışan süreçlere müdahale etme.
- Commit veya push yapma.

Promptu mevcut mobil PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa sonuç raporu ver. Endpointleri, değiştirilen dosyaları ve eksik kalan noktaları belirt.



Bu adım tamamlandığında dur. Sonraki PDD aşamasına geçme.
