# Veritabanı gereksinim izlenebilirliği

PDD-002’nin 115 gereksiniminden 96 tanesi tablo katkısıyla, 19 tanesi uygulama, REST veya dokümantasyon kapsamıyla eşlendi. Eşleme tasarım katkısını gösterir. [PDD-002 matrisi](../07-requirements-traceability.md)

| Tablo | FR | NFR | DR | BR |
| --- | --- | --- | --- | --- |
| `organizasyonlar` | FR-004, FR-064 | NFR-009, NFR-010 | DR-001, DR-011 | BR-001, BR-004, BR-006 |
| `kullanicilar` | FR-001, FR-002, FR-003, FR-004, FR-005, FR-013, FR-061, FR-062, FR-064, FR-065 | NFR-007, NFR-009, NFR-010, NFR-011, NFR-019 | DR-001, DR-005, DR-011 | BR-001, BR-002, BR-003, BR-004, BR-005, BR-006, BR-007 |
| `roller` | FR-005 | NFR-009 | DR-001 | BR-003 |
| `kullanici_rolleri` | FR-005, FR-013, FR-064 | NFR-009, NFR-010 | DR-001, DR-011 | BR-003, BR-004 |
| `mobil_oturumlar` | FR-001, FR-002, FR-003, FR-004, FR-006, FR-007, FR-063 | NFR-007, NFR-009, NFR-018 | DR-001, DR-011 | BR-003, BR-004, BR-005, BR-006, BR-007 |
| `mobil_cihazlar` | FR-006, FR-007, FR-058, FR-059, FR-060 | NFR-009, NFR-018, NFR-019 | DR-001, DR-011 | BR-004, BR-006 |
| `gorevler` | FR-008, FR-009, FR-010, FR-012, FR-013, FR-014, FR-015, FR-016, FR-017, FR-018, FR-025, FR-027, FR-028, FR-029, FR-030, FR-031, FR-040, FR-041, FR-042, FR-050, FR-065 | NFR-009, NFR-010, NFR-011, NFR-012, NFR-017 | DR-002, DR-003, DR-004, DR-005, DR-011, DR-012 | BR-001, BR-002, BR-008, BR-013, BR-015 |
| `gorev_islem_gecmisi` | FR-018, FR-020, FR-024, FR-039, FR-065 | NFR-010, NFR-011 | DR-005, DR-010, DR-011 | BR-002, BR-012, BR-013 |
| `bakim_formlari` | FR-026, FR-029, FR-031, FR-033, FR-034, FR-038, FR-039 | NFR-010, NFR-011, NFR-012, NFR-017 | DR-004, DR-010, DR-011, DR-012, DR-013 | BR-002, BR-011, BR-013, BR-015 |
| `ariza_mudahale_formlari` | FR-026, FR-041, FR-043, FR-045, FR-046 | NFR-010, NFR-011, NFR-012, NFR-017 | DR-010, DR-011, DR-012 | BR-002, BR-011, BR-013, BR-015 |
| `kontrol_listeleri` | FR-019, FR-022, FR-032 | NFR-010, NFR-011 | DR-006, DR-011, DR-013 | BR-002, BR-009 |
| `kontrol_listesi_maddeleri` | FR-019, FR-022, FR-032 | NFR-010, NFR-012 | DR-006, DR-011, DR-013 | BR-002, BR-009 |
| `kontrol_listesi_cevaplari` | FR-019, FR-022, FR-026, FR-032 | NFR-010, NFR-011, NFR-012 | DR-006, DR-011, DR-013 | BR-002, BR-009, BR-011 |
| `kullanilan_malzemeler` | FR-035, FR-038 | NFR-010, NFR-011, NFR-012 | DR-011, DR-013 | BR-002, BR-013, BR-015 |
| `saha_notlari` | FR-020, FR-034, FR-065 | NFR-010, NFR-011, NFR-012, NFR-019 | DR-010, DR-011, DR-013 | BR-002, BR-013 |
| `saha_fotograflari` | FR-021, FR-036, FR-044, FR-053, FR-054, FR-057 | NFR-010, NFR-011, NFR-012, NFR-019 | DR-007, DR-008, DR-011, DR-014 | BR-002, BR-014 |
| `musteri_imzalari` | FR-037, FR-056, FR-057 | NFR-010, NFR-011, NFR-012, NFR-019 | DR-009, DR-011 | BR-002, BR-014 |
| `onay_islemleri` | FR-008, FR-022, FR-023, FR-026, FR-059, FR-060 | NFR-010, NFR-011, NFR-012, NFR-016, NFR-017 | DR-006, DR-010, DR-011, DR-012 | BR-008, BR-009, BR-010, BR-011, BR-012, BR-013, BR-015 |
| `bildirimler` | FR-058, FR-059, FR-060 | NFR-010, NFR-011, NFR-019 | DR-005, DR-010, DR-011 | BR-001, BR-002, BR-011 |
| `bildirim_tercihleri` | FR-058, FR-059, FR-060 | NFR-010, NFR-011 | DR-001, DR-011 | BR-004 |
| `entegrasyon_kuyrugu` | FR-012, FR-013, FR-018, FR-021, FR-022, FR-023, FR-038, FR-043, FR-046 | NFR-010, NFR-016, NFR-017, NFR-018, NFR-019 | DR-008, DR-011, DR-012 | BR-008, BR-013, BR-014, BR-015 |
| `entegrasyon_kayitlari` | FR-038, FR-043, FR-046 | NFR-010, NFR-016, NFR-017, NFR-018 | DR-011, DR-012 | BR-015 |

## Doğrudan tablo ilişkisi bulunmayan gereksinimler

| Kimlik | Gerekçe |
| --- | --- |
| FR-011 | Ana sayfanın gerçek HTTP yanıtı kullanması uygulama kabul testidir. Kaynak kayıtlar FR-008–010 ile modellenir. |
| FR-047 | Müşteri listesi CRM REST okumasıdır. Yerel müşteri ana tablosu yoktur. |
| FR-048 | CRM müşteri–asansör ilişkisi CRM okuma sözleşmesinde doğrulanır. |
| FR-049 | Mevcut asansör ve fotoğraf verileri yetkili CRM okumasından gelir. Yerel saha fotoğrafı farklı kapsamdadır. |
| FR-051 | Kamera ve izin yönetimi Flutter kapsamındadır. Kaydedilen içeriği FR-054 kapsar. |
| FR-052 | Galeri seçimi ve izinleri Flutter kapsamındadır. Kaydedilen içeriği FR-054 kapsar. |
| FR-055 | Dokunmatik imza yakalama Flutter kapsamındadır. Saklama ilişkisini FR-056 kapsar. |
| NFR-001 | Katman sınırları mimari inceleme konusudur. |
| NFR-002 | Android uyumluluğu cihaz testidir. |
| NFR-003 | Ekran uyumu arayüz testidir. |
| NFR-004 | Bağlantı sınırını mimari ve dağıtım yapılandırması sağlar. |
| NFR-005 | REST sözleşmesi backend ve ağ katmanına aittir. |
| NFR-006 | HTTPS dağıtım ve iletişim kontrolüdür. |
| NFR-008 | Cihazdaki güvenli saklama Flutter/platform kontrolüdür. |
| NFR-013 | Hata sunumu istemci ve API sözleşmesi kapsamındadır. |
| NFR-014 | Yükleme durumunun sunumu istemci kapsamındadır. |
| NFR-015 | Boş sonuç durumu istemci kapsamındadır. |
| NFR-020 | Test altyapısı ve kabul senaryoları uygulama aşamasında yürütülür. |
| NFR-021 | Prompt arşivleme dokümantasyon yükümlülüğüdür. |

## Dış sözleşmeye bağlı kapsam

FR-012 ve FR-013 CRM oluşturma ve atama komutlarına bağlıdır. FR-021’in genel dosya parçası, FR-031’in CRM bakım takvimi ve durum bilgisi, FR-063’ün parola değişikliği ve FR-027’nin yeniden atama sonrası görünürlüğü [açık kararlarda](10-open-design-decisions.md) ele alınır. DR-002 ve DR-003 için sahiplik zincirini CRM doğrular.

## PDD-011 Flyway V4

| Gereksinim | Veritabanı karşılığı |
| --- | --- |
| FR-029, FR-032, BR-009 | Görev kapsamındaki kontrol listesi ve V4 madde bazlı Uygulanamaz izni |
| FR-033–FR-034, DR-010, DR-013 | Form taslağı, bağımsız yazma sürümü ve cevap ayrıntıları |
| DR-011, BR-002 | Var olan organizasyon ve görev ilişkileri, form ve cevap tekillikleri |

[Bakım veritabanı eşlemesi](../modules/maintenance/05-maintenance-database-mapping.md)

## PDD-012 Flyway V5

FS-003–FS-004, mevcut cevaplar ve madde güvenlik sınıflandırmasıyla izlenir. FS-005–FS-006, yerel görev/form kimliği, mevcut tenant ilişkileri ve taslak kilit sürümüyle izlenir. [Arıza ve servis veritabanı eşlemesi](../modules/fault-service/05-fault-service-database-mapping.md)
