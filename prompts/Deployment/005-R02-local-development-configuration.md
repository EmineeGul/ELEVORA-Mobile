# ELEVORA Mobile – Yerel Backend Başlatma Yapılandırmasının Kolaylaştırılması

Şu anda Spring Boot backend uygulamasını her başlattığımızda PostgreSQL bağlantı bilgilerini ve JWT anahtarını PowerShell ortam değişkenleri üzerinden yeniden tanımlamak zorunda kalıyoruz.



Bu işlemi kalıcı ve güvenli bir yerel geliştirme yapılandırmasıyla çöz.

## 1. Hedef

Backend dizininde yalnızca aşağıdaki komutu çalıştırarak uygulamayı başlatabilmek istiyorum:



`mvn spring-boot:run`



Maven Wrapper üzerinden de çalışabilmelidir:



`.\mvnw.cmd spring-boot:run`



Her çalıştırmada ortam değişkenlerini yeniden tanımlamak istemiyorum.

## 2. Veritabanı yapılandırması

Mevcut PostgreSQL bağlantısını kullan:

- Host: localhost
- Port: 5432
- Veritabanı: elevora_mobile_db
- Kullanıcı: elevora_mobile_user
- Backend portu: 8082

Veritabanı parolasını geliştiriciden güvenli şekilde al ve yalnızca Git tarafından takip edilmeyen yerel yapılandırmada sakla.

## 3. JWT yapılandırması

- Mevcut JWT doğrulama mekanizmasını koru.
- Yerel geliştirme için güvenli ve kalıcı bir JWT anahtarı oluştur.
- Her backend başlangıcında yeni JWT anahtarı oluşturulmasına gerek kalmasın.
- Anahtarı Git tarafından takip edilmeyen yerel yapılandırmada sakla.
- Mevcut token sürelerini ve güvenlik kurallarını değiştirme.

## 4. Yapılandırma ve güvenlik

- Mevcut application.properties dosyasını incele.
- Spring Boot'un yerel harici yapılandırma mekanizmasını kullan.
- Gerekirse Git tarafından takip edilmeyen yerel bir properties dosyası oluştur ve otomatik yüklenmesini sağla.
- .gitignore dosyasını gerekli şekilde güncelle.
- Gerçek parola ve JWT anahtarını GitHub'a yüklenebilecek hiçbir dosyaya yazma.
- Diğer geliştiriciler için gizli bilgi içermeyen örnek yapılandırma dosyası oluştur.
- Production ortamında güvenli ortam değişkenleriyle yapılandırma desteğini koru.
- CRM entegrasyonu için ileride kullanılacak yerel yapılandırma alanlarını destekle.
- Eksik CRM yapılandırmasında mevcut güvenli hata davranışını koru.

## 5. Korunacak mevcut yapı

- PostgreSQL veritabanı ve mevcut kayıtlar.
- Flyway V1 ve V2 migration dosyaları.
- 22 uygulama tablosu.
- Spring Security yapılandırması.
- JWT ve refresh token mekanizması.
- Katmanlı backend mimarisi.
- Mevcut REST API uçları.
- Flutter frontend.
- CRM projesi.

Gereksiz kaynak kod değişikliği veya yeni bağımlılık ekleme.

## 6. Doğrulama

Yeni bir terminal ortamında, DB ve JWT ortam değişkenlerini manuel olarak tanımlamadan aşağıdaki komutun çalıştığını doğrula:



`.\mvnw.cmd spring-boot:run`



Aşağıdaki kontrolleri gerçekleştir:

- PostgreSQL bağlantısı başarılı mı?
- Flyway doğrulaması başarılı mı?
- Spring Boot 8082 portunda açılıyor mu?
- JWT yapılandırması doğru yükleniyor mu?
- Mevcut backend testleri başarılı mı?
- Gizli yapılandırma dosyası Git tarafından dışlanıyor mu?

Test amacıyla başlattığın backend işlemini doğrulama sonrasında kapat. 8082 portunu açık bırakma.

## 7. PDD dokümantasyonu

Bu çalışmayı PDD-005-R02 olarak kaydet.



Promptu aşağıdaki dosyaya eksiksiz şekilde ekle:



`prompts/Deployment/005-R02-local-development-configuration.md`



Prompt indeksini güncelle ve README içerisindeki backend çalıştırma talimatlarını düzenle.



Hiçbir dokümantasyon dosyasına gerçek parola veya JWT anahtarı ekleme.



Önceki PDD promptlarını değiştirme.



Git commit veya push işlemi yapma.



İşlem sonunda değiştirilen dosyaları, gerçekleştirilen testleri ve yeni çalıştırma yöntemini raporla.
