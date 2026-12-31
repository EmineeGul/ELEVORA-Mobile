# PDD-030.1 – Otomatik Taslak Kaydetme ve CRM Saha Takibi

Mobil proje: C:\Mobil\ELEVORA Mobile



CRM projesi: C:\crm Bitirme\CRM



**Tek görev:** Mobil bakım, arıza ve servis formlarındaki değişikliklerin düşük kaynak tüketimiyle otomatik kaydedilmesini ve CRM Web görev detayında güncel olarak gösterilmesini sağla.



PDD-027.8.2 kapsamında geliştirilen CRM taslak aktarımını ve PDD-028.9 şifreli yerel taslak altyapısını yeniden kullan.

## 1. Mobil otomatik taslak kaydetme

- Bakım, arıza ve servis formlarındaki değişiklikleri mevcut şifreli yerel taslak altyapısıyla koru.
- Form açıkken 30 saniyede bir kaydedilmemiş değişiklik olup olmadığını kontrol et.
- Yalnızca değişiklik varsa mevcut taslak kayıt API'sini kullan.
- Değişiklik yoksa sunucuya istek gönderme.
- Taslak Kaydet butonuna basıldığında 30 saniyeyi beklemeden kayıt işlemini gerçekleştir.
- Başarılı mobil backend kaydından sonra mevcut CRM taslak aktarım mekanizmasını kullan.
- Otomatik kayıt sırasında formu, klavyeyi, kaydırma konumunu ve kullanıcının seçimlerini sıfırlama.
- Otomatik kayıtlarda gereksiz açılır pencere veya bildirim gösterme.
- Mevcut tasarıma uygun küçük bir kayıt durumu ve son başarılı kayıt zamanı göster.

## 2. Kayıt güvenliği ve performans

- Aynı görev için eş zamanlı birden fazla taslak kayıt isteği oluşturma.
- Önceki kayıt tamamlanmadan yeni kayıt başlatma.
- Kayıt sırasında yapılan yeni değişiklikleri kaybetme.
- Eski kayıtların yeni verilerin üzerine yazılmasını mevcut sürüm kontrolüyle engelle.
- İnternet kesintisinde şifreli yerel taslağı koru.
- Bağlantı geri geldiğinde oturum ve görev yetkisini doğruladıktan sonra bekleyen değişiklikleri kaydet.
- Başarısız isteklerde kontrolsüz tekrar döngüsü oluşturma.
- Mobil kayıt başarılı ancak CRM aktarımı başarısızsa iki durumu ayrı takip et. Mevcut güvenli tekrar mekanizması varsa kullan; yoksa sınırlamayı raporla.
- Sunucu kaydı doğrulanmadan yerel değişiklikleri kaydedilmiş kabul etme.
- Fotoğraf ve belgeleri her otomatik kayıtta tekrar yükleme.
- Form kapatıldığında zamanlayıcıyı durdur.
- Görev tamamlanırken devam eden kayıtların güvenli şekilde sonuçlanmasını ve son taslağın doğrulanmasını sağla.
- Taslak kaydetme işlemi görevin durumunu tamamlandı olarak değiştirmemeli.

## 3. CRM Web görev detayının güncellenmesi

- Mevcut Saha Personeli İşlem Bilgileri alanını kullan.
- Görev detay ekranı açık ve görünürken mevcut ilgili veri sorgulamasını 15 saniyelik aralıkla çalıştır.
- Bu alan için mevcut 5 saniyelik sorgulama varsa ikinci bir zamanlayıcı oluşturma; ilgili sorgulamayı 15 saniyeye düzenle.
- Ekran kapatıldığında veya görünür olmadığında ilgili otomatik sorgulamayı durdur.
- Önceki sorgu tamamlanmadan yeni sorgu başlatma.
- Kontrol listesi cevaplarını, teknisyen açıklamalarını, işlem ilerlemesini ve son başarılı veri aktarım zamanını gerçek verilerle göster.
- İlerleme yüzdesini gerçek kontrol listesi cevaplarından hesapla; bakımın tamamlandığı anlamına gelmesin.
- Geçici bağlantı hatalarında son başarılı verileri koru.
- Yönetici ekranındaki mevcut form ve bileşenleri yenileme sırasında sıfırlama.
- Saha personelinin taslak bilgileri yönetici için salt okunur kalmalı.
- Mevcut görev onay mekanizmasını değiştirme.

## 4. Mimari ve kapsam kuralları

- Mevcut mobil ve CRM backend mimarisini koru.
- Yeni WebSocket, Redis, Kafka veya mesajlaşma altyapısı oluşturma.
- Gereksiz yeni endpoint, tablo veya bağımlılık ekleme.
- Personel, organizasyon ve görev izolasyonunu koru.
- PDD-028 güvenli oturum yönetimini bozma.
- Mevcut Stitch ekran tasarımlarını değiştirme.
- Fotoğraf, belge ve rapor entegrasyonunu bu aşamada genişletme.

## Token tasarrufu kuralları

- Yalnızca ilgili mobil form provider'ları, repository'ler, taslak kayıt servisleri, CRM aktarım servisi, CRM görev detay ekranı ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Önceki PDD belgelerini topluca okuma.
- Gereksiz refactoring yapma.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Veritabanındaki mevcut kayıtları değiştirme.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 6 maddelik kısa sonuç raporu ver:

1. Mobil otomatik kayıt davranışı.
2. CRM taslak aktarımı.
3. Web otomatik yenileme davranışı.
4. Performans ve veri güvenliği önlemleri.
5. Değiştirilen dosyalar.
6. Bekleyen doğrulamalar ve teknik sınırlamalar.

Görev tamamlandığında dur. Başka modüllere geçme.
