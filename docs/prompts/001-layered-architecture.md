# PDD-001 — ELEVORA Mobile Katmanlı Mimari ve Proje Standartları

## 1. Prompt kimliği

- Prompt ID: PDD-001
- Prompt sürümü: 1.0.0
- Proje adı: ELEVORA Mobile
- Geliştirme aşaması: Katmanlı mimari oluşturulması
- Geliştirme yaklaşımı: Prompt Driven Development (PDD)
- Proje kök dizini: `C:\MOBİL\ELEVORA Mobile`
- Hedef platform: Android

## 2. Projenin amacı

ELEVORA Mobile, mevcut ELEVORA CRM web uygulamasına entegre edilecek, asansör bakım ve teknik servis süreçlerinin mobil cihazlar üzerinden yönetilmesini sağlayacak bir uygulamadır.

Uygulama ilerleyen aşamalarda kullanıcı yönetimi, rol bazlı yetkilendirme, görev yönetimi, bakım işlemleri, arıza kayıtları, saha operasyonları ve ilgili diğer iş süreçlerini destekleyecektir.

Bu promptun amacı herhangi bir işlevsel modül geliştirmek değildir. Yalnızca frontend ve backend projelerinin sürdürülebilir, genişletilebilir, test edilebilir ve katmanlı bir mimariye sahip olmasını sağlayacak temel dizin yapısını ve mimari standartları oluşturmaktır.

## 3. Mevcut proje durumu

Proje kök dizininde aşağıdaki iki proje önceden oluşturulmuştur:

- `frontend/`: Standart Flutter uygulaması.
- `backend/`: Standart Spring Boot Maven uygulaması.

Mevcut projeleri yeniden oluşturma.

Kurulu ve önceki aşamada doğrulanan teknoloji sürümleri:

### Frontend

- Flutter: 3.44.5 stable
- Dart: 3.12.2
- Android SDK: 36.1.0
- Flutter proje adı: `elevora_mobile`
- Organization: `com.elevora`
- Android application ID: `com.elevora.elevora_mobile`

### Backend

- Java: Eclipse Temurin 17.0.21
- Spring Boot: 4.0.10
- Maven: 3.9.15
- Group ID: `com.elevora`
- Artifact ID: `elevora-mobile`
- Base package: `com.elevora.mobile`
- Ana uygulama sınıfı: `ElevoraMobileApplication`
- Packaging: JAR
- Planlanan veritabanı: PostgreSQL 17
- API yaklaşımı: REST API

Mevcut backend bağımlılıkları:

- Spring Web MVC
- Spring Data JPA
- Spring Security
- Spring Validation
- PostgreSQL JDBC Driver
- Flyway
- Flyway PostgreSQL desteği
- Spring Boot Starter Test

Mevcut `bootstrap` profili, gerçek veritabanı bağlantısı kurulana kadar veri kaynağı otomatik yapılandırmasını ve Flyway'i geçici olarak devre dışı bırakmaktadır.

Bu profili değiştirme veya kaldırma.

İşleme başlamadan önce mevcut dosya sistemini ve proje yapılandırmalarını incele. Yukarıdaki bilgilerle gerçek proje arasında farklılık bulunursa kendiliğinden sürüm değiştirme veya yeniden kurulum yapma. Farklılığı raporla ve ilgili değişiklik için kullanıcı onayı bekle.

## 4. Genel mimari yaklaşımı

Frontend ve backend birbirinden bağımsız iki uygulama olarak geliştirilecektir.

Frontend, backend ile yalnızca tanımlanmış REST API sözleşmeleri üzerinden haberleşecektir.

Frontend doğrudan PostgreSQL veritabanına erişmeyecektir.

Backend tarafında katmanlı mimari, frontend tarafında ise katman sorumluluklarına göre ayrılmış bir Flutter mimarisi kullanılacaktır.

Her katman yalnızca kendisine tanımlanan sorumlulukları yerine getirecektir.

Bu prompt kapsamında yalnızca mimari klasörler ve bunlara ilişkin dokümantasyon oluşturulacaktır.

Henüz işlevsel sınıflar, servisler, API endpointleri veya ekranlar geliştirilmeyecektir.

## 5. Frontend klasör yapısı

Mevcut `frontend/` dizini içerisinde aşağıdaki yapıyı oluştur.

```text
frontend/
├── android/
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
├── lib/
│   ├── core/
│   │   ├── config/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── network/
│   │   ├── routes/
│   │   ├── storage/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── validators/
│   ├── models/
│   ├── services/
│   ├── repositories/
│   ├── providers/
│   ├── screens/
│   ├── widgets/
│   └── main.dart
├── test/
├── integration_test/
├── analysis_options.yaml
├── pubspec.yaml
└── pubspec.lock
```

Yukarıdaki yapı hedeflenen mimariyi göstermektedir. Flutter tarafından önceden oluşturulmuş ancak bu ağaçta gösterilmeyen standart dosyaları ve dizinleri silme.

Belirtilen klasör isimlerini değiştirme. Alternatif mimari isimlendirmeleri kullanma.

Henüz modüllere özel alt klasörler oluşturma.

### 5.1. Assets dizini

`assets/` dizini uygulamada kullanılacak statik kaynakları barındıracaktır.

- `assets/images/`: Logo, görseller ve uygulama içi resimler.
- `assets/icons/`: Özel ikon dosyaları.
- `assets/fonts/`: Projede kullanılacak özel yazı tipleri.

Bu aşamada herhangi bir logo, ikon, görsel veya font üretme ya da internetten indirme.

Assets dizinlerini henüz `pubspec.yaml` dosyasına tanımlama. Gerçek kaynaklar eklendiğinde ilgili tanımlamalar ayrı bir prompt ile gerçekleştirilecektir.

### 5.2. Core katmanı

`lib/core/` dizini bütün uygulama tarafından ortak kullanılan altyapı bileşenlerini barındıracaktır.

Alt dizinlerin sorumlulukları:

- `config/`: Ortam ve uygulama yapılandırmaları.
- `constants/`: Uygulama genelinde kullanılan sabit değerler.
- `errors/`: Ortak hata türleri ve hata yönetimi altyapısı.
- `network/`: HTTP istemcisi altyapısı, ağ yapılandırması ve ortak ağ bileşenleri.
- `routes/`: Merkezi navigasyon ve route tanımlamaları.
- `storage/`: Güvenli ve yerel veri saklama altyapısı.
- `theme/`: Renkler, tipografi, tema ve tasarım standartları.
- `utils/`: İş mantığı içermeyen ortak yardımcı fonksiyonlar.
- `validators/`: Tekrar kullanılabilir veri doğrulama kuralları.

Bu dizinlerde henüz Dart sınıfı oluşturma.

### 5.3. Models katmanı

`lib/models/` dizini uygulamada kullanılacak veri modellerini barındıracaktır.

Sorumlulukları:

- Backend üzerinden gelen verilerin Dart nesnelerine dönüştürülmesi.
- Backend'e gönderilecek veri yapılarının tanımlanması.
- JSON serialization ve deserialization işlemlerine ilişkin model tanımları.

Model sınıfları doğrudan HTTP isteği göndermemelidir.

Model sınıfları ekran, widget veya state management katmanlarına bağımlı olmamalıdır.

Bu aşamada herhangi bir model oluşturma.

### 5.4. Services katmanı

`lib/services/` dizini dış sistemlerle iletişim kuran servisleri barındıracaktır.

Sorumlulukları:

- REST API isteklerinin gerçekleştirilmesi.
- Backend endpointleriyle iletişim kurulması.
- API yanıtlarının işlenmesi.
- Ağ seviyesindeki hataların uygun şekilde üst katmanlara aktarılması.

Service katmanı ekran veya widget sınıflarına bağımlı olmamalıdır.

Service katmanı navigasyon işlemi gerçekleştirmemelidir.

Bu aşamada HTTP istemcisi veya API servisi geliştirme.

### 5.5. Repositories katmanı

`lib/repositories/` dizini veri erişiminin uygulamanın üst katmanlarından soyutlanmasını sağlayacaktır.

Sorumlulukları:

- Service katmanı üzerinden veri erişimini yönetmek.
- Veri kaynaklarına ilişkin uygulama seviyesindeki işlemleri koordine etmek.
- Veri erişim sonuçlarını state management katmanına aktarmak.
- Gerekli olduğunda veri kaynaklarının değiştirilmesini üst katmanlardan gizlemek.

Repository katmanı doğrudan widget veya ekran sınıflarına bağımlı olmamalıdır.

Bu aşamada repository interface veya implementation sınıfı oluşturma.

### 5.6. Providers katmanı

`lib/providers/` dizini uygulamanın state management ve sunum mantığı bileşenlerini barındıracaktır.

Sorumlulukları:

- Ekran durumlarının yönetilmesi.
- Loading, Success, Error ve Empty durumlarının yönetilmesi.
- Repository katmanı üzerinden uygulama işlemlerinin yürütülmesi.
- Kullanıcı etkileşimleri sonucunda uygulama durumunun güncellenmesi.

Provider katmanı doğrudan HTTP isteği göndermemelidir.

State management kütüphanesi henüz kesinleştirilmediği için Riverpod, Provider, Bloc veya başka bir kütüphane ekleme.

### 5.7. Screens katmanı

`lib/screens/` dizini uygulamanın bağımsız kullanıcı ekranlarını barındıracaktır.

Sorumlulukları:

- Kullanıcı arayüzlerinin oluşturulması.
- Kullanıcı etkileşimlerinin alınması.
- State management katmanından gelen durumların gösterilmesi.
- Merkezi navigasyon kurallarına uygun ekran geçişleri.

Ekranlar doğrudan HTTP isteği göndermemelidir.

Ekranlar doğrudan veritabanına erişmemelidir.

Ekranlar veri erişim ve iş mantığını kendi içerisinde barındırmamalıdır.

Bu aşamada login, dashboard veya başka bir ekran oluşturma.

### 5.8. Widgets katmanı

`lib/widgets/` dizini birden fazla ekranda kullanılabilecek ortak arayüz bileşenlerini barındıracaktır.

Örnek kullanım alanları:

- Ortak butonlar.
- Ortak form alanları.
- Loading bileşenleri.
- Hata gösterim bileşenleri.
- Boş veri durumu bileşenleri.
- Ortak kart ve liste bileşenleri.

Bu aşamada herhangi bir özel widget oluşturma.

### 5.9. Frontend bağımlılık yönü

Frontend veri erişim akışı aşağıdaki şekilde olacaktır:

```text
Screens / Widgets
        |
        v
Providers
        |
        v
Repositories
        |
        v
Services
        |
        v
Core / Network
        |
        v
Spring Boot REST API
```

Models katmanı veri taşıma amacıyla ilgili katmanlar tarafından kullanılabilir.

Core katmanı üst katmanlara bağımlı olmamalıdır.

Tekrar kullanılabilir widget bileşenleri mümkün olduğunca veri ve callback parametreleri üzerinden çalışmalıdır.

Döngüsel bağımlılıklar oluşturulmamalıdır.

Katmanlar atlanarak doğrudan veri erişimi gerçekleştirilmemelidir.

### 5.10. Flutter giriş noktası

Mevcut `lib/main.dart` dosyasını değiştirme.

Varsayılan Flutter başlangıç uygulamasını koru.

Henüz yeni bir `app.dart` dosyası oluşturma.

Mevcut widget testini değiştirme veya silme.

## 6. Backend klasör yapısı

Mevcut `backend/` dizini içerisinde aşağıdaki katmanlı mimariyi oluştur.

```text
backend/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/
│   │   │       └── elevora/
│   │   │           └── mobile/
│   │   │               ├── config/
│   │   │               ├── controller/
│   │   │               ├── service/
│   │   │               │   └── impl/
│   │   │               ├── repository/
│   │   │               ├── entity/
│   │   │               ├── dto/
│   │   │               │   ├── request/
│   │   │               │   └── response/
│   │   │               ├── mapper/
│   │   │               ├── security/
│   │   │               ├── exception/
│   │   │               ├── enums/
│   │   │               ├── validation/
│   │   │               └── ElevoraMobileApplication.java
│   │   └── resources/
│   │       ├── db/
│   │       │   └── migration/
│   │       ├── application.properties
│   │       └── application-bootstrap.properties
│   └── test/
│       └── java/
│           └── com/
│               └── elevora/
│                   └── mobile/
│                       ├── unit/
│                       └── integration/
├── .mvn/
├── mvnw
├── mvnw.cmd
└── pom.xml
```

Yukarıdaki ağaçta gösterilmeyen mevcut standart Spring Boot ve Maven dosyalarını silme.

Mevcut kaynak dosyalarını farklı paketlere taşıma.

### 6.1. Config katmanı

`com.elevora.mobile.config`

Uygulama genelinde kullanılacak Spring yapılandırmalarını barındıracaktır.

Örnek sorumluluklar:

- Uygulama yapılandırmaları.
- Bean tanımlamaları.
- Ortam bazlı yapılandırmalar.
- Gerekli altyapı bileşenlerinin yapılandırılması.

Bu aşamada configuration sınıfı oluşturma.

### 6.2. Controller katmanı

`com.elevora.mobile.controller`

HTTP isteklerinin karşılandığı REST API katmanıdır.

Sorumlulukları:

- HTTP isteklerini karşılamak.
- Request DTO nesnelerini almak.
- Girdi doğrulamalarını başlatmak.
- Service katmanını çağırmak.
- Uygun HTTP durum kodları ve Response DTO nesneleri döndürmek.

Controller içerisinde iş mantığı bulunmamalıdır.

Controller doğrudan Repository katmanını çağırmamalıdır.

JPA Entity nesneleri doğrudan API yanıtı olarak döndürülmemelidir.

Bu aşamada controller veya endpoint oluşturma.

### 6.3. Service katmanı

`com.elevora.mobile.service`

Uygulamanın iş mantığını temsil eden service interface tanımları burada bulunacaktır.

`com.elevora.mobile.service.impl`

Service interface'lerinin somut implementasyonları burada bulunacaktır.

Sorumlulukları:

- İş kurallarının uygulanması.
- İşlemlerin koordine edilmesi.
- Transaction yönetimi.
- İşlem seviyesindeki yetki kontrollerinin uygulanması.
- Repository ve mapper katmanlarının kullanılması.

Service katmanı Controller katmanına bağımlı olmamalıdır.

Service katmanı HTTP request veya response nesnelerine doğrudan bağımlı olmamalıdır.

Gelecekte bağımlılık enjeksiyonu için constructor injection kullanılacaktır.

Field injection kullanılmayacaktır.

Bu aşamada service interface veya implementation oluşturma.

### 6.4. Repository katmanı

`com.elevora.mobile.repository`

Veritabanı erişim işlemlerinden sorumlu olacaktır.

Sorumlulukları:

- Spring Data JPA üzerinden veri erişimi.
- CRUD işlemleri.
- Gereksinimlere uygun veritabanı sorguları.

Repository katmanında sunum mantığı veya HTTP işlemleri bulunmamalıdır.

Repository katmanı Service ve Controller katmanlarına bağımlı olmamalıdır.

Bu aşamada repository interface oluşturma.

### 6.5. Entity katmanı

`com.elevora.mobile.entity`

PostgreSQL veritabanındaki ilişkisel veri modelini temsil eden JPA Entity sınıflarını barındıracaktır.

Sorumlulukları:

- Tablo eşlemeleri.
- Sütun eşlemeleri.
- Primary key ve foreign key ilişkileri.
- Veritabanı ilişkilerinin tanımlanması.

Entity sınıfları doğrudan API sözleşmesi olarak kullanılmayacaktır.

Bu aşamada Entity sınıfı veya veritabanı tablosu oluşturma.

### 6.6. DTO katmanı

`com.elevora.mobile.dto.request`

API üzerinden alınan istemci isteklerinin veri yapılarını barındıracaktır.

`com.elevora.mobile.dto.response`

API üzerinden istemciye gönderilen yanıtların veri yapılarını barındıracaktır.

Request ve Response DTO sınıfları birbirinden ayrılacaktır.

Hassas veriler Response DTO nesnelerine dahil edilmeyecektir.

Bu aşamada DTO sınıfı oluşturma.

### 6.7. Mapper katmanı

`com.elevora.mobile.mapper`

Entity ve DTO nesneleri arasındaki dönüşüm işlemlerini gerçekleştirecektir.

Mapper sınıflarında veritabanı sorgusu veya iş mantığı bulunmamalıdır.

Bu aşamada mapper sınıfı oluşturma ve MapStruct gibi ek bağımlılıklar ekleme.

### 6.8. Security katmanı

`com.elevora.mobile.security`

Authentication ve Authorization altyapısını barındıracaktır.

İlerleyen aşamalarda:

- Kimlik doğrulama.
- Oturum ve token yönetimi.
- Rol bazlı erişim kontrolü.
- İşlem bazlı yetkilendirme.
- Güvenlik filtreleri.
- Kullanıcı kimliğinin doğrulanması.

Bu aşamada JWT, SecurityFilterChain, kullanıcı doğrulama servisi veya özel güvenlik filtresi oluşturma.

Mevcut Spring Security davranışını değiştirme.

### 6.9. Exception katmanı

`com.elevora.mobile.exception`

Uygulama genelindeki hata yönetimi bileşenlerini barındıracaktır.

İlerleyen aşamalarda özel exception sınıfları ve merkezi exception handler burada tanımlanacaktır.

Bu aşamada exception sınıfı veya global exception handler oluşturma.

### 6.10. Enums katmanı

`com.elevora.mobile.enums`

Uygulamada kullanılan sınırlı ve önceden tanımlanmış değer kümelerini temsil eden enum sınıflarını barındıracaktır.

Bu aşamada rol, görev durumu, bakım durumu veya başka bir enum oluşturma.

### 6.11. Validation katmanı

`com.elevora.mobile.validation`

Standart Bean Validation kurallarının dışında ihtiyaç duyulabilecek özel doğrulama bileşenlerini barındıracaktır.

Bu aşamada validator veya özel validation annotation oluşturma.

### 6.12. Backend bağımlılık yönü

Backend veri erişim akışı aşağıdaki şekilde olacaktır:

```text
Flutter REST API Request
          |
          v
Controller
          |
          v
Service Interface
          |
          v
Service Implementation
          |
          v
Repository
          |
          v
PostgreSQL
```

DTO, Entity ve Mapper katmanları kendi sorumlulukları doğrultusunda kullanılacaktır.

Security altyapısı ilerleyen aşamalarda isteklerin kimlik doğrulama ve yetkilendirme süreçlerini yönetecektir.

Döngüsel bağımlılık oluşturulmayacaktır.

Controller doğrudan Repository kullanmayacaktır.

Repository iş mantığı içermeyecektir.

## 7. Veritabanı migration yapısı

Flyway migration dosyaları ilerleyen aşamalarda aşağıdaki dizinde tutulacaktır:

`backend/src/main/resources/db/migration/`

Bu aşamada yalnızca dizini oluştur.

Herhangi bir SQL dosyası oluşturma.

PostgreSQL veritabanı oluşturma.

Mevcut CRM veritabanına bağlanma veya müdahale etme.

`application.properties` ve `application-bootstrap.properties` dosyalarını değiştirme.

Veritabanı tasarımı, bağlantı ayarları ve migration stratejisi daha sonra ayrı bir PDD promptu ile tanımlanacaktır.

## 8. Test dizinleri

### Frontend

- `frontend/test/`: Unit ve widget testleri.
- `frontend/integration_test/`: Mobil uygulama entegrasyon testleri.

### Backend

- `backend/src/test/java/com/elevora/mobile/unit/`: Unit testler.
- `backend/src/test/java/com/elevora/mobile/integration/`: Integration testler.

Mevcut başlangıç testlerini taşıma, değiştirme veya silme.

Bu aşamada yeni test sınıfı oluşturma.

Yalnızca gelecekte kullanılacak test dizinlerini hazırla.

## 9. Kodlama ve isimlendirme standartları

### Genel kurallar

- Kaynak kod dosyaları UTF-8 formatında olacaktır.
- Teknik isimlendirmeler İngilizce olacaktır.
- Değişken, sınıf, metot ve dosya isimleri anlaşılır olacaktır.
- Gereksiz kısaltmalar kullanılmayacaktır.
- Sabit değerler gereksiz şekilde tekrar edilmeyecektir.
- Katman sorumlulukları birbirine karıştırılmayacaktır.
- Gelecekte geliştirilecek modüller bu mimariye uyacaktır.
- Gizli anahtarlar, parolalar ve erişim tokenları kaynak kod içerisinde saklanmayacaktır.

### Flutter isimlendirme standartları

- Dosya isimleri: `snake_case`
- Sınıf isimleri: `PascalCase`
- Widget isimleri: `PascalCase`
- Değişken ve metot isimleri: `camelCase`
- Dizin isimleri: küçük harf ve gerektiğinde `snake_case`

### Java isimlendirme standartları

- Package isimleri: küçük harf.
- Sınıf ve interface isimleri: `PascalCase`.
- Metot ve değişken isimleri: `camelCase`.
- Sabit değerler: `UPPER_SNAKE_CASE`.

İlerleyen aşamalarda modül isimlendirmeleri aşağıdaki örneklere uygun olacaktır:

- `TaskController`
- `TaskService`
- `TaskServiceImpl`
- `TaskRepository`
- `Task`
- `TaskRequest`
- `TaskResponse`
- `TaskMapper`

Bunlar yalnızca isimlendirme örnekleridir. Bu prompt kapsamında bu sınıfları oluşturma.

## 10. Boş klasörlerin Git üzerinde korunması

Git boş klasörleri doğrudan takip etmediği için bu prompt kapsamında oluşturulan ve boş kalan en alt seviyedeki dizinlere boş bir `.gitkeep` dosyası ekle.

İçerisinde başka dosya veya takip edilebilir alt dizin bulunan klasörlere gereksiz `.gitkeep` dosyası ekleme.

Klasörleri Git üzerinde korumak amacıyla boş Java veya Dart sınıfları oluşturma.

## 11. PDD dokümantasyon yapısı

Proje kök dizininde aşağıdaki dokümantasyon yapısını oluştur.

```text
ELEVORA Mobile/
├── frontend/
├── backend/
├── docs/
│   ├── architecture/
│   │   └── README.md
│   ├── modules/
│   │   └── .gitkeep
│   └── prompts/
│       ├── README.md
│       └── 001-layered-architecture.md
├── AGENTS.md
└── README.md
```

### 11.1. Ana README.md

Proje kök dizinindeki `README.md` dosyasında aşağıdaki bilgiler bulunmalıdır:

- Proje adı: ELEVORA Mobile.
- Projenin amacı.
- Mevcut ELEVORA CRM ile planlanan entegrasyon.
- Frontend ve backend teknolojileri.
- Katmanlı mimari yaklaşımı.
- PDD geliştirme yaklaşımı.
- Frontend ve backend dizinlerinin kısa açıklaması.
- Mimari dokümantasyon bağlantısı.
- PDD prompt arşivi bağlantısı.
- Projenin mevcut geliştirme durumu.

Aşağıdaki bağlantıları göreli Markdown bağlantıları olarak ekle:

- `[Katmanlı Mimari](docs/architecture/README.md)`
- `[PDD Prompt Arşivi](docs/prompts/README.md)`
- `[PDD-001](docs/prompts/001-layered-architecture.md)`

Henüz geliştirilmemiş özellikleri tamamlanmış olarak gösterme.

Mevcut bir README dosyası bulunuyorsa ilgili içeriği koruyarak gerekli bölümleri ekle.

### 11.2. Mimari README.md

`docs/architecture/README.md` dosyasında aşağıdaki bilgileri dokümante et:

- Frontend mimarisi.
- Backend mimarisi.
- Tam klasör yapıları.
- Her katmanın sorumlulukları.
- Katmanlar arasındaki bağımlılık yönleri.
- Yasaklanan katmanlar arası erişimler.
- Kodlama standartları.
- İsimlendirme standartları.
- Test dizinlerinin sorumlulukları.
- Migration dizininin sorumluluğu.
- Henüz kesinleştirilmemiş teknik kararlar.

Bu dokümanı mevcut promptta belirtilen mimari kurallara dayanarak oluştur.

Promptta bulunmayan yeni mimari kararlar üretme.

### 11.3. PDD prompt arşivi

`docs/prompts/001-layered-architecture.md` dosyasını oluştur.

Bu dosyaya şu anda sana verilen PDD-001 promptunun tamamını, ilk başlığından son talimatına kadar eksiksiz şekilde kaydet.

Aşağıdaki kurallara kesinlikle uy:

- Promptu özetleme.
- Promptu yeniden yazma.
- Promptu kısaltma.
- Başlıkları değiştirme.
- Teknik gereksinimleri değiştirme.
- Bölüm atlama.
- Prompt içerisinde bulunmayan talimatlar ekleme.
- Promptun içine kendi işlem raporunu ekleme.

Prompt arşivi, yapay zekâya gerçekten verilen talimatları içermelidir.

Dosyayı UTF-8 Markdown formatında sakla.

Promptun tamamına erişemiyorsan eksik veya tahmini bir kopya oluşturma. Kullanıcıya durumu bildir ve tam prompt metnini iste.

### 11.4. Prompt arşivi README.md

`docs/prompts/README.md` dosyasında aşağıdaki sütunlardan oluşan bir Markdown tablosu oluştur:

- Prompt ID
- Prompt adı
- Sürüm
- İlgili modül
- Durum
- Prompt dosyası

İlk kayıt:

- Prompt ID: PDD-001
- Prompt adı: Katmanlı Mimari ve Proje Standartları
- Sürüm: 1.0.0
- İlgili modül: Proje mimarisi
- Durum: Gerçek uygulama ve doğrulama sonucuna göre belirlenmelidir.
- Prompt dosyası: `001-layered-architecture.md`

Başarısız veya eksik kontroller bulunuyorsa durumu tamamlandı olarak işaretleme.

İlerleyen aşamalarda yeni promptlar bu arşive kronolojik olarak eklenecektir.

Önceden kaydedilmiş promptların içeriği değiştirilmemelidir.

Revizyonlar ayrı Markdown dosyalarında saklanmalıdır.

### 11.5. AGENTS.md

Proje kök dizininde `AGENTS.md` dosyasını oluştur.

Bu dosya, ilerleyen aşamalarda projede çalışacak yapay zekâ destekli geliştirme araçlarının uyması gereken ortak kuralları içerecektir.

Aşağıdaki kuralları tanımla:

1. Kod değişikliği yapmadan önce ilgili PDD dokümanlarını oku.
2. `docs/architecture/README.md` dosyasındaki mimari standartlara uy.
3. Kullanıcı tarafından onaylanmamış mimari değişiklikleri gerçekleştirme.
4. Frontend ve backend katmanlarının sorumluluklarını koru.
5. Kullanıcı talebinin kapsamı dışında işlev geliştirme.
6. Mevcut çalışan özellikleri izinsiz değiştirme.
7. Yeni bağımlılık veya teknoloji eklemeden önce kullanıcı onayı al.
8. Mevcut teknoloji sürümlerini izinsiz değiştirme.
9. Veritabanı şemasını ilgili PDD dokümanı olmadan değiştirme.
10. Mevcut CRM sistemine izinsiz müdahale etme.
11. Her resmi PDD promptunu değiştirmeden ilgili Markdown dosyasında sakla.
12. Revizyon promptlarını eski promptların üzerine yazma.
13. Gerçekleştirilen değişiklikleri ve test sonuçlarını raporla.
14. Çalıştırılmamış testleri başarılı olarak gösterme.
15. Belirsiz veya çelişkili gereksinimler bulunursa tahminde bulunmadan kullanıcıdan açıklama iste.
16. Güvenlik kontrollerini yalnızca frontend tarafına bırakma.
17. Gizli bilgileri kaynak kod veya dokümantasyonda saklama.
18. Kullanıcı istemedikçe Git commit veya push gerçekleştirme.

AGENTS.md dosyasına bu promptun kapsamı dışında yeni teknik tercihler ekleme.

## 12. Bu aşamada kesinlikle yapılmayacak işlemler

- Yeni Flutter projesi oluşturmak.
- Yeni Spring Boot projesi oluşturmak.
- Mevcut proje dosyalarını yeniden üretmek.
- Login veya register ekranı geliştirmek.
- Dashboard geliştirmek.
- Tema veya renk paleti oluşturmak.
- Logo veya görsel eklemek.
- Özel Flutter widget oluşturmak.
- State management kütüphanesi eklemek.
- HTTP istemcisi eklemek.
- API endpoint geliştirmek.
- Entity veya DTO sınıfı oluşturmak.
- Controller, Service veya Repository sınıfı oluşturmak.
- JWT mekanizması geliştirmek.
- Veritabanı oluşturmak.
- SQL migration dosyası oluşturmak.
- Mevcut CRM sistemine bağlanmak.
- Kullanıcı rolleri tanımlamak.
- Mock data oluşturmak.
- SDK veya bağımlılık sürümlerini değiştirmek.
- Mevcut başlangıç uygulamalarını değiştirmek.
- Git commit veya push gerçekleştirmek.

## 13. Uygulama sırası

Aşağıdaki sırayı takip et:

1. Mevcut proje kök dizinini doğrula.
2. Frontend ve backend projelerinin mevcut durumunu incele.
3. PDD promptunu arşiv dosyasına eksiksiz kaydet.
4. Frontend katmanlı mimari dizinlerini oluştur.
5. Backend katmanlı mimari dizinlerini oluştur.
6. Assets, migration ve test dizinlerini oluştur.
7. Gerekli boş dizinlere `.gitkeep` dosyalarını ekle.
8. Mimari dokümantasyonunu oluştur.
9. Ana README dosyasını oluştur veya güncelle.
10. AGENTS.md dosyasını oluştur.
11. Oluşturulan klasör yapısını kontrol et.
12. Mevcut uygulamaların analiz ve test kontrollerini gerçekleştir.
13. Prompt arşivi indeksini gerçek sonuçlara göre güncelle.
14. Sonuç raporunu hazırla.
15. Sonraki geliştirme aşamasına geçmeden dur.

## 14. Doğrulama ve test işlemleri

Frontend dizininde aşağıdaki kontrolleri gerçekleştir:

```bash
flutter analyze
flutter test
```

Proje yolunda Türkçe karakter ve boşluk bulunduğu için Flutter analiz sunucusunun daha önce hata verdiği bilinmektedir.

Aynı hata tekrar oluşursa mevcut proje yolunu değiştirme. Gerekirse yalnızca doğrulama amacıyla kullanılmayan bir sürücü harfine geçici dizin eşlemesi yap ve işlem tamamlandığında eşlemeyi kaldır.

Geçici eşleme yapılamıyorsa hatayı raporla.

Alternatif olarak aşağıdaki kontrolü gerçekleştir:

```bash
dart analyze --fatal-infos
```

Alternatif Dart analizinin sonucunu Flutter analizinden ayrı olarak raporla.

Backend dizininde aşağıdaki komutu çalıştır:

```bash
mvnw.cmd -B -ntp verify
```

Mevcut Java 17 ortamını kullan.

Veritabanı bağlantısı gerektiren yeni testler oluşturma.

Başlangıç testlerinin çalışabilmesi için mevcut `bootstrap` yapılandırmasını koru.

Her komut için çalıştırılma durumunu, çıkış kodunu ve gerçek sonucunu raporla.

Test hatalarını gizlemek için test dosyalarını değiştirme, testleri devre dışı bırakma veya test atlama parametreleri kullanma.

## 15. Kabul kriterleri

Bu promptun tamamlanmış kabul edilebilmesi için:

- [ ] Mevcut Flutter projesi korunmuş olmalıdır.
- [ ] Mevcut Spring Boot projesi korunmuş olmalıdır.
- [ ] Frontend katmanları belirtilen isimlerle oluşturulmuş olmalıdır.
- [ ] Backend katmanları belirtilen isimlerle oluşturulmuş olmalıdır.
- [ ] Assets dizinleri oluşturulmuş olmalıdır.
- [ ] Migration dizini oluşturulmuş olmalıdır.
- [ ] Test dizinleri oluşturulmuş olmalıdır.
- [ ] Boş dizinler gerekli `.gitkeep` dosyalarıyla korunmuş olmalıdır.
- [ ] Katman sorumlulukları dokümante edilmiş olmalıdır.
- [ ] Katmanlar arasındaki bağımlılık yönleri dokümante edilmiş olmalıdır.
- [ ] Ana README dosyası hazırlanmış olmalıdır.
- [ ] AGENTS.md dosyası hazırlanmış olmalıdır.
- [ ] PDD-001 promptunun tamamı arşivlenmiş olmalıdır.
- [ ] Prompt arşivi indeksine PDD-001 kaydı eklenmiş olmalıdır.
- [ ] Flutter analiz ve test sonuçları doğrulanmış olmalıdır.
- [ ] Spring Boot derleme ve test sonuçları doğrulanmış olmalıdır.
- [ ] Mevcut teknoloji sürümleri korunmuş olmalıdır.
- [ ] Yeni işlevsel modül geliştirilmemiş olmalıdır.
- [ ] Mevcut CRM sistemine müdahale edilmemiş olmalıdır.

Başarısız veya doğrulanamayan kriterleri açıkça belirt.

## 16. Beklenen sonuç raporu

İşlem tamamlandığında aşağıdaki başlıklarla bir sonuç raporu sun:

1. Gerçekleştirilen işlemler.
2. Oluşturulan frontend klasör ağacı.
3. Oluşturulan backend klasör ağacı.
4. Oluşturulan PDD dokümantasyon dosyaları.
5. Yeni oluşturulan dosyalar.
6. Değiştirilen mevcut dosyalar.
7. Flutter analiz ve test sonuçları.
8. Spring Boot derleme ve test sonuçları.
9. Kabul kriterlerinin gerçekleşme durumu.
10. Karşılaşılan hatalar ve çözülemeyen problemler.
11. Kullanıcı onayı gerektiren konular.

Gerçekleştirmediğin işlemleri gerçekleştirilmiş olarak raporlama.

Yalnızca bu prompt kapsamında tanımlanan işlemleri gerçekleştir.

Kendi başına ek özellik geliştirme veya alternatif mimari oluşturma.

Belirsizlik durumunda tahmin yürütme.

PDD-001 tamamlandığında dur ve kullanıcının bir sonraki talimatını bekle.