# PDD-028.11 ve PDD-028.12 – Güvenli Mobil Oturum Yönetimi Testleri ve Kapanış

Mobil proje: C:\Mobil\ELEVORA Mobile



CRM projesi: C:\crm Bitirme\CRM



Amaç: PDD-028.1 ile PDD-028.10 arasındaki geliştirmeleri doğrula, tespit edilen doğrudan ilgili hataları gider ve gerçek sonuçlarla PDD kapanış raporunu hazırla.

## Görev 1 – PDD-028.11: Hedefli Testler ve Doğrulama

Yalnızca güvenli oturum yönetimiyle ilgili aşağıdaki senaryoları doğrula:

### Backend ve CRM

- JWT ve refresh token yaşam döngüsü.
- Atomik refresh token rotation.
- Kullanılmış refresh tokenın tekrar kullanımında ilgili oturumun iptali.
- İptal işleminin transaction rollback sonrasında korunması.
- İptal edilmiş oturumun access token ile erişememesi.
- Bağımsız cihaz oturumlarının korunması.
- Bilinmeyen tokenların diğer oturumları etkilememesi.
- CRM parola ve organizasyon oturum sürümü değişiklikleri.
- Yeni girişin eski iptal edilmiş oturumları canlandırmaması.
- Personel ve şirket erişim iptali.
- Geçici CRM bağlantı hatalarında güvenli davranış.
- İlk zorunlu parola değişikliği.

### Flutter

- Eş zamanlı 401 yanıtlarında tek refresh isteği.
- Gecikmiş 401 yanıtları ve en fazla bir otomatik tekrar.
- Eski refresh yanıtının kapatılmış oturumu geri yüklememesi.
- 401/403 ve geçici bağlantı hatalarının ayrıştırılması.
- Kaybolan refresh yanıtının güvenli yönetimi.
- Güvenli token saklama ve token çifti tutarlılığı.
- Uygulama yeniden açıldığında oturum geri yükleme.
- Arka plandan dönüşte oturum doğrulama.
- İnternet kesintisinde oturumun korunması.
- Şifreli form taslaklarının geri yüklenmesi.
- Kullanıcı, organizasyon ve görev bazlı taslak izolasyonu.
- Başarısız sunucu kaydında taslakların korunması.
- Çevrimiçi ve çevrimdışı çıkış.
- Çıkış sırasında devam eden refresh işlemlerinin güvenli sonlandırılması.

### Migration ve derleme

- Mobil V12 ve V13 migration dosyalarını kontrol et.
- Migrationları izole test veritabanında doğrula.
- Mevcut geliştirme veritabanına izinsiz migration uygulama.
- Veri silme, Flyway clean veya mevcut migration geçmişini değiştirme.
- İlgili CRM ve mobil backend derlemelerini doğrula.
- Flutter analyze ve ilgili Flutter testlerini çalıştır.
- Mevcut ilgili testleri yeniden kullan; yalnızca eksik kritik senaryolar için yeni test yaz.
- Gerekli Android derleme kontrolünü gerçekleştir.
- Sadece PDD-028 kapsamındaki tespit edilmiş hataları düzelt.
- Başarısız testleri silme, atlama veya beklentilerini yapay şekilde değiştirme.

PDD-028.10 kapsamında çevrimdışı çıkış sonrasında sunucu iptalinin otomatik tamamlanamadığı biliniyor. Bu sınırlamayı doğrula. Güvenli bağımsız iptal mekanizması mevcut değilse yeni ve kapsamlı bir sistem geliştirme; sonucu KISMİ olarak raporla.



Gerçek cihaz gerektiren senaryolar çalıştırılamıyorsa bunları MANUEL DOĞRULAMA BEKLİYOR olarak işaretle.

## Görev 2 – PDD-028.12: Dokümantasyon ve Kapanış

- PDD-028.1 ile PDD-028.12 arasındaki aşamaların sonuç tablosunu hazırla.
- Mevcut güvenli oturum mimarisini kısa şekilde belgele.
- CRM kimlik doğrulama ve mobil JWT oturumlarının ilişkisini açıkla.
- Migration durumlarını kaydet.
- Çalıştırılan testlerin gerçek sayılarını ve sonuçlarını kaydet.
- Başarısız, atlanan ve çalıştırılmayan testleri ayrı göster.
- Güvenlik sınırlamalarını ve manuel doğrulama gerektiren senaryoları belirt.
- Çevrimdışı sunucu iptali sınırlamasını açıkça belgele.
- Kaybolan refresh yanıtlarında yeniden giriş gerekebileceğini belirt.
- PDD arşivini ve README indeksini güncelle.
- Birleşik promptu değiştirmeden arşivle.

## Token tasarrufu kuralları

- Yalnızca PDD-028 ile doğrudan ilgili kaynak ve test dosyalarını, geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Önceki PDD belgelerini topluca okuma.
- İlgisiz modüllerde refactoring yapma.
- Gereksiz bağımlılık ekleme.
- Aynı başarılı testi gereksiz yere tekrar çalıştırma.
- Çalışan kullanıcı süreçlerini izinsiz durdurma.
- Geçici test süreçlerini işlem sonunda kapat.
- Commit veya push yapma.
- Gerçek token ve şifre değerlerini raporlama.

## Sonuç raporu

Kısa ve sayısal bir rapor hazırla:

1. CRM backend test sonuçları.
2. Mobil backend test sonuçları.
3. Flutter test, analyze ve Android derleme sonuçları.
4. V12/V13 migration doğrulama sonuçları.
5. Düzeltilen hatalar.
6. PDD aşama durumları.
7. Kalan güvenlik sınırlamaları ve manuel doğrulamalar.
8. Genel sonuç: PASS, PARTIAL veya FAIL.

Doğrulanmamış özellikleri başarılı gösterme. Kritik testler başarısızsa veya gerekli doğrulamalar eksikse PDD-028'i tamamen kapatılmış ilan etme.



Bu iki görev tamamlandığında dur. Yeni PDD aşamasına geçme.
