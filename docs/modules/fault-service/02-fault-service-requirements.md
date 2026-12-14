# Arıza ve Servis İşlemi gereksinimleri

| Kimlik | Gereksinim | Uygulama ve doğrulama |
| --- | --- | --- |
| FS-001 | Arıza ve servis kontrolü mevcut görev başlatma ve devam akışından açılır. | Görev Detayı, Flutter ekranı ve açık görev API testi |
| FS-002 | İlk inceleme, teşhis veya servis değerlendirmesi, müdahale, son kontroller, sonuç ve takip kaydedilir. | FaultServiceDraft, PostgreSQL taslak ve Flutter provider testleri |
| FS-003 | Başarılı, Başarısız, Uygulanamaz ve Gerçekleştirilemedi ayrı kaydedilir. | FaultServiceRules ve zorunlu güvenlik kontrolü entegrasyon testi |
| FS-004 | Güvenlik sınıflandırması eksikliği ve başarısız veya gerçekleştirilememiş güvenlik kontrolü kullanım önerisini sınırlar. | SafetyControl alanı, backend ve Flutter testleri |
| FS-005 | Taslak sürümü, gerçek başlangıç ve organizasyon izolasyonu korunur. | Eşzamanlı açma, HTTP 409, yetki ve durum testleri |
| FS-006 | CRM bağımsız yerel görevler ve arıza formları yerel PK ile çalışır. | V5, iki yerel örnek görev ve PostgreSQL entegrasyon testleri |

Mevcut FR ve BR kimlikleri korunmuştur. [İzlenebilirlik matrisi](../../07-requirements-traceability.md)
