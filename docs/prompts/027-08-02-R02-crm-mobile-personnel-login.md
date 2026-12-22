# PDD-027.8.2-R02 – CRM Üzerinden Oluşturulan Mobil Personelin Giriş Hatası

Proje dizinleri:

- CRM: C:\crm Bitirme\CRM
- Mobil: C:\Mobil\ELEVORA Mobile

**Tek görev:** CRM web üzerinden oluşturulan aktif ve mobil erişimi açık saha personelinin ELEVORA Mobile uygulamasına giriş yapamama sorununu tespit et ve gider.



Mevcut test personelleri:

- Ömer Dündar – [odzirve@gmail.com](mailto:odzirve@gmail.com)
- Nihan Dündar – [ndzirve@gmail.com](mailto:ndzirve@gmail.com)

Mobil uygulama erişim yetkisi bulunmadığı veya şifrenin hatalı olduğu uyarısını gösteriyor.



Kontrol et:

- CRM personel oluşturma işlemi ile ilişkili kullanıcı hesabının oluşturulması.
- Personel ve kullanıcı kimliği ilişkisi.
- MOBILE_ONLY erişim türü.
- FIELD_PERSONNEL rol eşleştirmesi.
- Şirket, personel ve kullanıcı aktiflik durumları.
- BCrypt şifre kaydetme ve doğrulama işlemleri.
- Zorunlu şifre değiştirme durumunun mobil giriş akışına etkisi.
- CRM dahili login ve access endpointleri.
- Mobil backendin aktif CRM kimlik sağlayıcısı ve servis tokenı yapılandırması.
- Flutter hata mesajlarının gerçek backend hatasıyla uyumu.

Mevcut iki test personelinin veritabanı kayıtlarını salt okunur sorgularla inceleyebilirsin. Şifreleri, hash değerlerini ve servis tokenlarını raporda gösterme.



Sorunun gerçek nedenini belirle ve yalnızca gerekli düzeltmeyi yap.



Beklenen davranış:

- CRM üzerinden mobil erişimi açık oluşturulan saha personeli kendi e-posta ve şifresiyle mobil uygulamaya giriş yapabilmeli.
- İlk girişte gerekli mobil kullanıcı ve organizasyon eşleştirmesi otomatik yapılmalı.
- Mobil erişimi kapalı veya pasif personel giriş yapamamalı.
- Web kullanıcıları mobil uygulamaya, MOBILE_ONLY kullanıcıları web uygulamasına giriş yapamamalı.
- Mevcut güvenlik kontrolleri ve tenant izolasyonu korunmalı.

Kurallar:

- Güvenlik kontrollerini devre dışı bırakarak sorunu çözme.
- Zorunlu şifre değiştirme kontrolünü güvenlik gerekçesi olmadan kaldırma.
- Kullanıcı şifrelerini izinsiz değiştirme.
- Tüm repoyu tarama.
- Yalnızca ilgili dosyaları ve geçerli AGENTS.md dosyalarını incele.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Çalışan süreçleri durdurma.
- Yalnızca gerekli hata doğrulamalarını yap.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik rapor ver: kök neden, yapılan düzeltme, değiştirilen dosyalar, doğrulama sonucu ve mevcut personellerin yeniden oluşturulmasının gerekip gerekmediği.



Bu görev tamamlandığında dur.
