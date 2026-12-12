# ELEVORA Mobile

ELEVORA Mobile, asansör bakım ve teknik servis süreçlerini mobil cihazlardan yönetmek için geliştirilen bir Android uygulaması ve REST API projesidir. Mevcut ELEVORA CRM ile entegrasyon planlanmaktadır.

- `frontend/` Flutter ve Dart ile geliştirilen Android uygulamasını içerir. Sunum, durum yönetimi ve veri erişimi ayrı katmanlara ayrılır.
- `backend/` Java 17, Spring Boot ve Maven kullanan REST API projesini içerir. PostgreSQL 17 ve Flyway veri altyapısını sağlar.

Geliştirme Prompt Driven Development (PDD) yaklaşımıyla yürütülür. Resmî promptlar özgün metinleriyle arşivlenir ve revizyonlar ayrı dosyalarda tutulur.

Başlangıç projeleri ve katmanlı mimari PDD-001 kapsamında hazırlandı. Proje kapsamı ve gereksinimler PDD-002 kapsamında belgelendi. Mobil veritabanı modeli ve CRM veri eşlemesi PDD-003 kapsamında tasarlandı. PDD-004 kapsamında yerel PostgreSQL şeması Flyway ile kuruldu ve backend bağlantısı doğrulandı.

- [Katmanlı Mimari](docs/architecture/README.md)
- [PDD Prompt Arşivi](docs/prompts/README.md)
- [PDD-001](docs/prompts/001-layered-architecture.md)
- [PDD-002](docs/prompts/002-requirements-analysis.md)
- [PDD-003](docs/prompts/003-database-design.md)
- [PDD-004](docs/prompts/004-database-implementation.md)
- [PDD-005](docs/prompts/005-authentication-authorization-backend.md)
- [PDD-006](docs/prompts/006-login-frontend.md)
- [PDD-006](docs/prompts/006-login-frontend.md)
- [PDD-005](docs/prompts/005-authentication-authorization-backend.md)
- [Veritabanı tasarımı ve dokümanları](docs/database/01-database-overview.md)
- [Veritabanı kurulumu ve backend başlangıcı](docs/database/11-database-installation.md)
- [Migration doğrulama sonuçları](docs/database/12-migration-validation.md)

## Mobil kimlik doğrulama

PDD-006, Flutter giriş ekranını ve güvenli cihaz oturumu yönetimini sağlar. Android emülatöründe debug API adresi `http://10.0.2.2:8082` olur. Fiziksel cihaz ve canlı ortam için `--dart-define=MOBILE_API_BASE_URL=https://...` ile Mobile Backend adresi verilir. [Flutter gereksinimleri](docs/modules/authentication/08-login-frontend-requirements.md) · [Mimari](docs/modules/authentication/09-login-frontend-architecture.md) · [Test sonuçları](docs/modules/authentication/10-login-frontend-test-results.md)

PDD-006, Flutter giriş ekranını ve güvenli cihaz oturumu yönetimini sağlar. Android emülatöründe debug API adresi `http://10.0.2.2:8082` olur. Fiziksel cihaz ve canlı ortam için `--dart-define=MOBILE_API_BASE_URL=https://...` ile Mobile Backend adresi verilir. [Flutter gereksinimleri](docs/modules/authentication/08-login-frontend-requirements.md) · [Mimari](docs/modules/authentication/09-login-frontend-architecture.md)

PDD-005 Spring Security, JWT, tenant ve oturum yönetimini mobil backend'e ekler. Gerçek kullanıcı girişi CRM mobil kimlik uçlarının kurulmasına bağlıdır.

- [Kimlik doğrulama gereksinimleri](docs/modules/authentication/01-authentication-requirements.md)
- [Mobil API sözleşmesi](docs/modules/authentication/03-api-contract.md)
- [CRM servis sözleşmesi](docs/modules/authentication/05-crm-authentication-contract.md)
- [Güvenlik ve çalışma ortamı ayarları](docs/modules/authentication/06-security-and-session-management.md)
- [Test senaryoları ve sonuçları](docs/modules/authentication/07-test-scenarios-and-results.md)

## Mobil kimlik doğrulama

PDD-005 Spring Security, JWT, tenant ve oturum yönetimini mobil backend'e ekler. Gerçek kullanıcı girişi CRM mobil kimlik uçlarının kurulmasına bağlıdır.

- [Kimlik doğrulama gereksinimleri](docs/modules/authentication/01-authentication-requirements.md)
- [Mobil API sözleşmesi](docs/modules/authentication/03-api-contract.md)
- [CRM servis sözleşmesi](docs/modules/authentication/05-crm-authentication-contract.md)
- [Güvenlik ve çalışma ortamı ayarları](docs/modules/authentication/06-security-and-session-management.md)
- [Test senaryoları ve sonuçları](docs/modules/authentication/07-test-scenarios-and-results.md)

## Kapsam ve gereksinim dokümanları

- [Proje kapsamı](docs/01-project-overview.md)
- [Fonksiyonel gereksinimler](docs/02-functional-requirements.md)
- [Fonksiyonel olmayan gereksinimler](docs/03-non-functional-requirements.md)
- [Veri gereksinimleri](docs/04-data-requirements.md)
- [İş kuralları](docs/05-business-rules.md)
- [Kullanıcı rolleri ve izinleri](docs/06-user-roles-and-permissions.md)
- [Gereksinim izlenebilirliği](docs/07-requirements-traceability.md)
- [CRM entegrasyon analizi](docs/08-crm-integration-analysis.md)
