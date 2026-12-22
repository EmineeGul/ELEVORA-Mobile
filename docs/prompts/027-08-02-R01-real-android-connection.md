# PDD-027.8.2-R01 – Gerçek Android Cihaz Bağlantı Hatası

CRM: C:\crm Bitirme\CRM\
Mobil: C:\Mobil\ELEVORA Mobile



**Tek görev:** Gerçek Android telefonda giriş sırasında görülen "İnternet bağlantınızı kontrol edin" hatasının kök nedenini tespit et ve gider.



Şu anda dört uygulama da kullanıcı tarafından başlatılmış durumda.

- CRM backend: 8081
- Mobil backend: 8082
- Android cihaz: 409f896a
- Mobil başlatma komutu: `.\run.cmd`

Kontrol edilecek noktalar:

- ADB cihaz bağlantısı ve Reverse port yönlendirmesi.
- run.cmd tarafından seçilen API adresi.
- AppConfig içerisindeki HTTP adres doğrulaması.
- Android debug manifest ve network security yapılandırması.
- ADB logcat üzerinden gerçek bağlantı hatası.
- Mobil backend erişilebilirliği.
- Mobil backendin CRM backend ile haberleşmesi.
- İki backendin ortak servis tokenı ve aktif kimlik sağlayıcısı.
- Flutter hata yönetiminin gerçek hatayı yanlışlıkla internet bağlantısı hatası olarak gösterip göstermediği.

Sorunun kök nedenini kanıtla ve yalnızca gerekli düzeltmeyi yap.



Kurallar:

- Mevcut çalışan süreçleri durdurma.
- Üretim güvenliğini gevşetme.
- Servis tokenlarını raporda gösterme.
- Veritabanı kayıtlarını değiştirme.
- Tüm repoyu tarama.
- Gereksiz refactoring yapma.
- Yeni özellik ekleme.
- Commit veya push yapma.
- Yalnızca gerekli bağlantı kontrollerini gerçekleştir.

Düzeltme sonrasında standart başlatma komutları korunmalıdır. Kullanıcı her çalıştırmada manuel IP, token veya ADB ayarı yapmak zorunda kalmamalıdır.



Promptu PDD arşivine kaydet ve indeksi güncelle.



En fazla 5 maddelik rapor ver: kök neden, yapılan düzeltme, değiştirilen dosyalar, doğrulama sonucu ve kullanıcının yapması gereken işlem.



Bu görev tamamlandığında dur.
