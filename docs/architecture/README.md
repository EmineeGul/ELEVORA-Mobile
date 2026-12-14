# ELEVORA Mobile katmanlı mimarisi

Flutter ve Spring Boot bağımsız uygulamalardır. Flutter, backend ile tanımlı REST API sözleşmeleri üzerinden haberleşir. PostgreSQL erişimi backend sorumluluğundadır.

## Frontend klasör yapısı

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

Flutter tarafından oluşturulan standart dosyalar, mimari ağaçta ayrıca gösterilmese de proje yapısının parçasıdır.

| Dizin | Sorumluluk |
|---|---|
| `assets/images/`, `assets/icons/`, `assets/fonts/` | Logo ve görseller, özel ikonlar ve yazı tipleri. Gerçek kaynaklar eklendiğinde `pubspec.yaml` tanımları ayrı bir PDD ile yapılır. |
| `lib/core/config/` | Ortam ve uygulama yapılandırmaları. |
| `lib/core/constants/` | Uygulama genelinde kullanılan sabitler. |
| `lib/core/errors/` | Ortak hata türleri ve hata yönetimi altyapısı. |
| `lib/core/network/` | HTTP istemcisi, ağ yapılandırması ve ortak ağ bileşenleri. |
| `lib/core/routes/` | Merkezi navigasyon ve route tanımları. |
| `lib/core/storage/` | Güvenli ve yerel veri saklama altyapısı. |
| `lib/core/theme/` | Renk, tipografi, tema ve tasarım standartları. |
| `lib/core/utils/` | İş mantığı içermeyen ortak yardımcı fonksiyonlar. |
| `lib/core/validators/` | Tekrar kullanılabilir doğrulama kuralları. |
| `lib/models/` | İstek ve yanıt veri modelleri ile JSON dönüşümleri. |
| `lib/services/` | REST istekleri, yanıtların işlenmesi ve ağ hatalarının üst katmanlara aktarılması. |
| `lib/repositories/` | Servis üzerinden veri erişimini soyutlama, kaynakları koordine etme ve sonuçları durum yönetimine aktarma. |
| `lib/providers/` | Kullanıcı etkileşimlerinden doğan durum değişiklikleri ve loading, success, error, empty durumları. İşlemler repository üzerinden yürütülür. |
| `lib/screens/` | Ekranlar, kullanıcı etkileşimleri, durumun sunumu ve merkezi kurallara uygun navigasyon. |
| `lib/widgets/` | Birden fazla ekranda kullanılabilen ortak arayüz bileşenleri. |
| `test/`, `integration_test/` | Sırasıyla birim ve widget testleri ile mobil entegrasyon testleri. |

Veri erişim yönü **Screens / Widgets → Providers → Repositories → Services → Core / Network → Spring Boot REST API** şeklindedir. İlgili katmanlar veri taşımak için modelleri kullanabilir. Ortak widget’lar mümkün olduğunca veri ve callback parametreleriyle çalışır.

- Core üst katmanlara bağımlı olamaz. Modeller HTTP isteği gönderemez veya ekran, widget ve durum yönetimi bileşenlerine bağımlı olamaz.
- Servisler ekran veya widget kullanamaz ve navigasyon yapamaz. Repository ekran veya widget’a bağımlı olamaz.
- Provider ve ekran doğrudan HTTP isteği gönderemez. Ekran veritabanına erişemez ve veri erişim ya da iş mantığı barındıramaz.
- Katman atlama ve döngüsel bağımlılık yasaktır.

## Backend klasör yapısı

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

Spring Boot ve Maven tarafından oluşturulan standart dosyalar proje yapısının parçasıdır. Başlangıç testi mevcut paketinde kalır.

Aşağıdaki Java paketleri `com.elevora.mobile` altındadır.

| Paket veya dizin | Sorumluluk |
|---|---|
| `config` | Spring bean tanımları, ortam ve altyapı yapılandırmaları. |
| `controller` | HTTP isteğini karşılama, request DTO doğrulamasını başlatma, service çağrısı ve HTTP durum koduyla response DTO döndürme. |
| `service`, `service.impl` | Sırasıyla arayüzler ve uygulamaları. İş kuralları, işlem koordinasyonu, transaction yönetimi, işlem düzeyinde yetki kontrolleri, repository ve mapper kullanımı. |
| `repository` | Spring Data JPA üzerinden CRUD ve veritabanı sorguları. |
| `entity` | JPA tablo ve sütun eşlemeleri, birincil ve yabancı anahtarlar ile ilişkiler. |
| `dto.request`, `dto.response` | API istek ve yanıt sözleşmeleri için ayrı veri yapıları. Yanıt DTO’ları hassas veri içeremez. |
| `mapper` | Entity ve DTO dönüşümleri. |
| `security` | Kimlik doğrulama, oturum ve token yönetimi, rol ve işlem bazlı erişim kontrolü, güvenlik filtreleri. |
| `exception` | Ortak hata türleri ve merkezi hata yönetimi. |
| `enums` | Önceden tanımlı, sınırlı değer kümeleri. |
| `validation` | Standart Bean Validation kurallarına ek özel doğrulamalar. |
| `src/main/resources/db/migration/` | Gelecekteki Flyway migration dosyaları. |
| `src/test/java/com/elevora/mobile/unit/` | Birim testleri. |
| `src/test/java/com/elevora/mobile/integration/` | Entegrasyon testleri. |

Veri erişim yönü **Flutter REST isteği → Controller → Service arayüzü → Service uygulaması → Repository → PostgreSQL** şeklindedir. DTO, Entity ve Mapper kendi sorumluluklarına göre kullanılır. Security isteklerin kimlik doğrulama ve yetkilendirme süreçlerini yönetecektir.

- Controller doğrudan repository çağıramaz, iş mantığı içeremez ve JPA entity döndüremez.
- Service, controller’a veya HTTP istek ve yanıt nesnelerine bağımlı olamaz. Bağımlılık enjeksiyonunda constructor injection kullanılır. Field injection kullanılmaz.
- Repository, service veya controller’a bağımlı olamaz. İş mantığı, sunum mantığı ve HTTP işlemleri içeremez.
- Mapper veritabanı sorgusu veya iş mantığı içeremez. Döngüsel bağımlılık yasaktır.

## Kodlama ve isimlendirme standartları

Kaynak dosyaları UTF-8 kullanır. Teknik adlar İngilizce ve açıklayıcı olmalıdır. Gereksiz kısaltmalardan ve sabit değer tekrarından kaçınılır. Katman sorumlulukları korunur. Gizli anahtarlar, parolalar ve erişim tokenları kaynak kodda saklanmaz.

| Öğe | Flutter | Java |
|---|---|---|
| Dosya | `snake_case` | |
| Sınıf ve tür | Sınıf ve widget için `PascalCase` | Sınıf ve interface için `PascalCase` |
| Değişken ve metot | `camelCase` | `camelCase` |
| Dizin veya paket | Küçük harf, gerektiğinde `snake_case` | Küçük harfli paket adı |
| Sabit | | `UPPER_SNAKE_CASE` |

Java’da örnek modül adları `TaskController`, `TaskService`, `TaskServiceImpl`, `TaskRepository`, `Task`, `TaskRequest`, `TaskResponse` ve `TaskMapper` biçimindedir.

## Sonraki PDD’lerde ele alınacak konular

Durum yönetimi kütüphanesi henüz belirlenmemiştir. Veritabanı tasarımı, PostgreSQL bağlantı ayarları ve migration stratejisi ayrı bir PDD ile tanımlanacaktır. Mevcut `bootstrap` profili, bağlantı kurulana kadar veri kaynağı otomatik yapılandırmasını ve Flyway’i geçici olarak devre dışı tutar.

## Mobil navigasyon

Ortak uygulama kabuğu ve rol hedefleri [mobil navigasyon mimarisi](03-mobile-navigation-architecture.md) belgesinde açıklanır. Bakım ekranının katmanları, yetki sınırları ve kayıt transaction'ı [Bakım İşlemi mimarisinde](../modules/maintenance/02-maintenance-operation-architecture.md) tanımlanır.
