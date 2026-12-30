# Gereksinim izlenebilirliği

## PDD-020

| Gereksinim | Katmanlar | Kaynak ve kanıt |
| --- | --- | --- |
| Kişisel liste, sayaçlar, filtreler | ApprovalHistoryScreen, ApprovalHistoryProvider, ApprovalHistoryRepository | gorevler, personalHistoryFiltersCountsAndPages |
| Değerlendirmeler ve revizyon | ApprovalHistoryServiceImpl, WorkflowServiceImpl | onay_islemleri, gorev_islem_gecmisi, workflowLocksSnapshotsAndPreservesWorkingTime |
| Geçmiş rapor ve PDF | ReportSections, ReportPdf, ApprovalHistoryApi | gonderim_icerigi, ReportPdfTests, approval_history_test.dart |

[İzlenebilirlik](modules/task-approval-history/02-requirements.md) · [38 backend ve 28 Flutter senaryosu](modules/task-approval-history/08-test-results.md)

## PDD-019

[Bölüm bazında durumlar](modules/customer-signature-delivery/02-requirements.md) · [Test karşılıkları](modules/customer-signature-delivery/08-test-results.md)

| Gereksinim | Uygulama | Kalıcı kayıt | Kanıt |
| --- | --- | --- | --- |
| Teslim ve imza | DeliveryScreen, DeliveryProvider, DeliveryController | musteri_imzalari | service_report_test.dart ve AuthenticationIntegrationTests |
| Raporla bağ ve geçmiş | ReportServiceImpl, DeliveryRepository | servis_raporlari ve rapor_kopyasi | DeliveryMigrationTests ve eşzamanlı değişiklik testi |
| Atomik gönderim | WorkflowServiceImpl, DeliveryServiceImpl.bind | gorevler, onay_islemleri, bildirimler | workflowLocksSnapshotsAndPreservesWorkingTime |

## PDD-018

[İş kuralları](modules/operation-summary-report/04-business-rules.md) · [Otomatik testler](modules/operation-summary-report/08-test-results.md) · [Manuel kabul](modules/operation-summary-report/09-manual-acceptance.md)

| Kimlik ve gereksinim | Kaynak | Kural | Backend | Flutter | Veritabanı | Test | Durum |
|---|---|---|---|---|---|---|---|
| RPT-018-01 Ortak ekran | 018, 008–010 | Üç görev türü | ReportController | OperationSummaryScreen | gorevler | service_report_test | Widget geçti, görsel kabul bekliyor |
| RPT-018-02 Teknik değerlendirme | 018, 011, 012 | Kaynak form geçerliliği | MaintenanceRules, FaultServiceRules | ReportSections | bakim_formlari, ariza_mudahale_formlari | Bakım ve kritik arıza | Uygulandı |
| RPT-018-03 Kanıt | 018, 013 | Aktif ve ilgili dosyalar | AttachmentRepository | FileImageView | gorev_dosyalari | taskFilesAreScopedAndRetrySafe | Geçti |
| RPT-018-04 Malzeme | 018, 014, 015 | Tek kullanım, ayrı ihtiyaç | MaterialRepository | ServiceReport.uses | kullanilan_malzemeler | Karma birimler | Geçti |
| RPT-018-05 Taslak | 018, 016 | Unicode ve sürüm | ReportRepository | ReportProvider | servis_raporlari | Eşzamanlı kayıt | Geçti |
| RPT-018-06 Beyan | 018 | Kaynak değişince yeniden doğrulama | ReportServiceImpl | ReportProvider | beyan_icerik_ozeti | Teknik form değişikliği | Geçti |
| RPT-018-07 Süre ve gönderim | 018, 017, 017-R01 | Tek transaction | WorkflowServiceImpl | Görevi Bitir | gorevler, onay_islemleri | workflowLocksSnapshotsAndPreservesWorkingTime | Geçti |
| RPT-018-08 Erişim | 018, 012-B | Atama ve organizasyon | TenantContext, TaskRepository | ReportProvider | organizasyon_id | Yönetici ve yabancı görev | Geçti |
| RPT-018-09 Ön izleme | 018 | Salt okunur | ReportService | OperationSummaryScreen | gonderim_icerigi | Ön izleme ve revizyon | Geçti |
| RPT-018-10 Çıkış ve yenileme | 018 | Kaydet veya vazgeç | ReportService | PopScope, AppShell | servis_raporlari | Kaynak ekranlarından dönüş | Widget geçti, cihaz kabulü bekliyor |

## PDD-017

| Gereksinim | Uygulama | Doğrulama |
|---|---|---|
| §5–12 Gönderim, süre ve kilit | WorkflowServiceImpl, WorkTimer, TaskElapsedTime, V8 | TaskServiceTests, maintenance_screen_test, workflowLocksSnapshotsAndPreservesWorkingTime |
| §13–19 Onay, revizyon, bildirim ve atomiklik | WorkflowController, WorkflowRepository, onay_islemleri ve bildirimler | [Entegrasyon sonuçları](modules/task-completion-workflow/08-test-results.md) |
| §20–22 Ekran, rol ve regresyon | TaskDetailProvider, bakım ve müdahale ekranları | [Android kabulü](modules/task-completion-workflow/09-manual-acceptance.md) |

[PDD-002 arşivi](prompts/002-requirements-analysis.md) başlangıç satırlarının kaynağıdır. Senaryonun beklenen sonucu kabul kriterinde yer alır. İlişki sütununda — işareti, doğrudan ilişki bulunmadığını veya sütunun kayıt türüne uygulanmadığını gösterir.

PDD-005, FR-001–FR-004, FR-006, FR-007 ve BR-001–BR-007 için mobil backend kapsamını ve test eşlemesini belgeler. Gerçek CRM girişi ve mobil istemci davranışı ayrı kabul adımlarıdır. Adminin saha yetkisi, mevcut görev ve saha gereksinimlerine bağlanmıştır. [PDD-005 gereksinim eşlemesi](modules/authentication/01-authentication-requirements.md) · [Test sonuçları](modules/authentication/07-test-scenarios-and-results.md)

## Fonksiyonel gereksinimler

PDD-006, FR-001–FR-007 için Flutter formu, erişim hataları, doğrulanan profil ve oturum yönetimini ekler. FR-005 için rol bazlı yönlendirme callback’i bulunur. Hedef ekranlar ve gerçek CRM hesabıyla uçtan uca kabul ayrı aşamalardır. [Flutter gereksinim eşlemesi](modules/authentication/08-login-frontend-requirements.md)

| Kimlik | Açıklama | Modül | Kullanıcı rolü | Kabul kriteri | İlişkili veri gereksinimi | İlişkili iş kuralı | Durum | PDD | Test senaryosu |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| FR-001 | Yönetici mevcut şirket hesabıyla giriş yapabilmelidir. | Kimlik doğrulama | Şirket yöneticisi | Geçerli ve aktif şirket hesabı yönetici oturumu açar. | DR-001 | BR-003, BR-004 | Backend mock ile doğrulandı, gerçek CRM bekliyor | PDD-002, PDD-005 | TS-FR-001 |
| FR-002 | Saha personeli tanımlanmış mobil hesabıyla giriş yapabilmelidir. | Kimlik doğrulama | Saha personeli | Geçerli ve mobil erişimi açık hesap saha oturumu açar. | DR-001 | BR-003, BR-004 | Backend mock ile doğrulandı, gerçek CRM bekliyor | PDD-002, PDD-005 | TS-FR-002 |
| FR-003 | Mobil erişimi kapalı saha personeli giriş yapamamalıdır. | Kimlik doğrulama | Saha personeli | Doğru parola ile giriş reddedilir ve oturum oluşmaz. | DR-001 | BR-007 | Backend mock ile doğrulandı | PDD-002, PDD-005 | TS-FR-003 |
| FR-004 | Pasif kullanıcılar ve pasif şirketler sisteme erişememelidir. | Kimlik doğrulama | Her iki rol | Pasif kullanıcı ve pasif şirket ayrı ayrı denendiğinde giriş ve korumalı erişim reddedilir. | DR-001 | BR-006 | Backend mock ile doğrulandı | PDD-002, PDD-005 | TS-FR-004 |
| FR-005 | Kullanıcı rolüne uygun ana sayfaya yönlendirilmelidir. | Kimlik doğrulama | Her iki rol | İki rol başarılı girişte kendi ana sayfasını açar. | DR-001 | BR-003, BR-004 | Planlandı | PDD-002 | TS-FR-005 |
| FR-006 | Kullanıcı güvenli şekilde çıkış yapabilmelidir. | Kimlik doğrulama | Her iki rol | Çıkışla yerel oturum verisi temizlenir ve korumalı ekranlar tekrar giriş ister. | DR-001 | BR-003, BR-004 | Backend doğrulandı, mobil istemci bekliyor | PDD-002, PDD-005 | TS-FR-006 |
| FR-007 | Geçersiz ve süresi dolmuş oturumlar güvenli biçimde yönetilmelidir. | Kimlik doğrulama | Her iki rol | Geçersiz ve süresi dolmuş oturumlarla korumalı veri alınamaz. | DR-001 | BR-003, BR-004 | Backend doğrulandı | PDD-002, PDD-005 | TS-FR-007 |
| FR-008 | Yönetici şirketinin görev, bakım, arıza ve onay bekleyen işlem özetlerini görebilmelidir. | Ana sayfa | Şirket yöneticisi | Dört özet yalnızca ilgili şirketin kayıtlarıyla eşleşir. | DR-004, DR-005, DR-012 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-008 |
| FR-009 | Saha personeli kendi atamalarının özetini görebilmelidir. | Ana sayfa | Saha personeli | Başka personele ait görevler özete dahil edilmez. | DR-005 | BR-002 | Planlandı | PDD-002 | TS-FR-009 |
| FR-010 | Görev durumları ve öncelikleri görüntülenebilmelidir. | Ana sayfa | Her iki rol | Görünen durum ve öncelikler backend kayıtlarıyla eşleşir. | DR-005 | BR-008 | Planlandı | PDD-002 | TS-FR-010 |
| FR-011 | Ana sayfa gerçek backend verilerini kullanmalıdır. | Ana sayfa | Her iki rol | Backend kaydı değişip sayfa yenilendiğinde özet güncel veriyi gösterir. | DR-004, DR-005, DR-012 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-011 |
| FR-012 | Yönetici görev oluşturabilmelidir. | Görev yönetimi | Şirket yöneticisi | Geçerli girişle görev ilgili şirket kapsamında kaydedilir. | DR-005 | BR-001, BR-002, BR-008 | Planlandı | PDD-002 | TS-FR-012 |
| FR-013 | Yönetici görevi uygun personele atayabilmelidir. | Görev yönetimi | Şirket yöneticisi | Uygun personel ataması kaydedilir ve uygunsuz atama reddedilir. | DR-001, DR-005, DR-011 | BR-001, BR-002, BR-005 | Planlandı | PDD-002 | TS-FR-013 |
| FR-014 | Görev müşteri, asansör, bakım veya destek kaydıyla ilişkilendirilebilmelidir. | Görev yönetimi | Şirket yöneticisi | Her ilişki türü için yetkili kayıt bağlanabilir ve yanlış şirket ilişkisi reddedilir. | DR-002, DR-003, DR-004, DR-005, DR-011 | BR-001, BR-015 | Planlandı | PDD-002 | TS-FR-014 |
| FR-015 | Saha personeli yalnızca kendisine atanan görevleri görebilmelidir. | Görev yönetimi | Saha personeli | Liste ve detay erişiminde başka personelin görevi sunulmaz. | DR-005 | BR-002 | Planlandı | PDD-002 | TS-FR-015 |
| FR-016 | Yetkili kullanıcı görev detayını görüntüleyebilmelidir. | Görev yönetimi | Her iki rol | Yetkili görev açıldığında ilgili kayıt ve bağlantılar görünür. | DR-005 | BR-001, BR-002, BR-008 | Planlandı | PDD-002 | TS-FR-016 |
| FR-017 | Görevler durum, öncelik ve tarihe göre filtrelenebilmelidir. | Görev yönetimi | Her iki rol | Her filtre, tek başına ve birlikte uygulandığında yalnızca eşleşen yetkili görevleri gösterir. | DR-005 | BR-001, BR-002, BR-008 | Planlandı | PDD-002 | TS-FR-017 |
| FR-018 | Saha personeli kendi görevini başlatabilmelidir. | Görev yönetimi | Saha personeli | Başlatılabilir atanmış görev mevcut CRM akışındaki çalışma durumuna geçer. | DR-005 | BR-001, BR-002, BR-008 | Planlandı | PDD-002 | TS-FR-018 |
| FR-019 | Görev kontrol listesi doldurulabilmelidir. | Görev yönetimi | Saha personeli | Girilen maddeler doğru görev altında yeniden görüntülenir. | DR-005, DR-006 | BR-002, BR-009 | Planlandı | PDD-002 | TS-FR-019 |
| FR-020 | Yapılan işlemler ve saha notları kaydedilebilmelidir. | Görev yönetimi | Saha personeli | Kaydedilen işlem ve not ilgili görevin detayında görünür. | DR-005, DR-010 | BR-002, BR-013 | Planlandı | PDD-002 | TS-FR-020 |
| FR-021 | Göreve dosya ve fotoğraf eklenebilmelidir. | Görev yönetimi | Saha personeli | Yüklenen geçerli dosya ve fotoğraf ilgili görevde yetkili kullanıcıya görünür. | DR-005, DR-007 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-021 |
| FR-022 | Görev yönetici onayına gönderilebilmelidir. | Görev yönetimi | Saha personeli | Geçerli görev onay bekler ve eksik zorunlu maddeyle gönderim reddedilir. | DR-005, DR-006, DR-010 | BR-008, BR-009, BR-012 | Planlandı | PDD-002 | TS-FR-022 |
| FR-023 | Yönetici bekleyen görevi onaylayabilmeli veya düzeltmeye gönderebilmelidir. | Görev yönetimi | Şirket yöneticisi | Her iki işlem doğru CRM durumuna geçer ve geçmişte görünür. | DR-005, DR-010 | BR-008, BR-010, BR-012 | Planlandı | PDD-002 | TS-FR-023 |
| FR-024 | Görev işlem geçmişi görüntülenebilmelidir. | Görev yönetimi | Her iki rol | Yetkili kullanıcı geçmişte işlemi, kullanıcıyı ve zamanı görür. | DR-005, DR-010 | BR-001, BR-002, BR-012 | Planlandı | PDD-002 | TS-FR-024 |
| FR-025 | Mevcut görev durumları ve öncelik kümeleri korunmalıdır. | Görev yönetimi | Her iki rol | Kayıt ve filtreler belgelenen değer kümelerine dayanır ve tanımsız değer kabul edilmez. | DR-005 | BR-008 | Planlandı | PDD-002 | TS-FR-025 |
| FR-026 | Saha personeli düzeltmeye dönen görevini düzenleyip yeniden gönderebilmelidir. | Görev yönetimi | Saha personeli | Atanmış personelin güncellediği görev, zorunlu koşullar sağlandığında yeniden onay bekler. | DR-005, DR-006, DR-010 | BR-009, BR-011, BR-012 | Planlandı | PDD-002 | TS-FR-026 |
| FR-027 | Saha personeli tamamladığı görevleri görüntüleyebilmelidir. | Görev yönetimi | Saha personeli | Tamamlanan kendi görevleri görüntülenir ve başkalarının kayıtları sunulmaz. | DR-005 | BR-002, BR-013 | Planlandı | PDD-002 | TS-FR-027 |
| FR-028 | Yönetici şirketinin bakım kayıtlarını görüntüleyebilmelidir. | Bakım yönetimi | Şirket yöneticisi | Şirketin bakım kayıtları görünür ve diğer şirket kayıtları erişime kapalıdır. | DR-004 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-028 |
| FR-029 | Saha personeli kendisine atanmış bakımları görüntüleyebilmelidir. | Bakım yönetimi | Saha personeli | Başka teknisyene ait bakımlar liste ve detayda sunulmaz. | DR-004 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-029 |
| FR-030 | Bakıma bağlı müşteri ve asansör bilgileri görüntülenebilmelidir. | Bakım yönetimi | Her iki rol | Bakım detayında doğru müşteri ve asansör görünür. | DR-002, DR-003, DR-004 | BR-001, BR-002 | Planlandı | PDD-002 | TS-FR-030 |
| FR-031 | Bakımın planlanan tarihi ve durumu gösterilmeli, mevcut CRM durumları ve form yapısı dikkate alınmalıdır. | Bakım yönetimi | Her iki rol | Tarih ve durum CRM kaydıyla karşılaştırılır ve form alanlarının uyumu doğrulanır. | DR-004 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-031 |
| FR-032 | Bakım kontrol listesi doldurulabilmelidir. | Bakım yönetimi | Saha personeli | Kontrol maddelerinin değerleri ilgili bakımda saklanır. | DR-004, DR-013 | BR-002 | Planlandı | PDD-002 | TS-FR-032 |
| FR-033 | Yapılan bakım işlemleri kaydedilebilmelidir. | Bakım yönetimi | Saha personeli | Girilen bakım işlemi doğru bakım kaydından okunur. | DR-004, DR-013 | BR-002 | Planlandı | PDD-002 | TS-FR-033 |
| FR-034 | Sorunlar ve teknisyen notları kaydedilebilmelidir. | Bakım yönetimi | Saha personeli | Sorun ve not bilgisi tekrar açıldığında görünür. | DR-004, DR-013 | BR-002 | Planlandı | PDD-002 | TS-FR-034 |
| FR-035 | Kullanılan malzemelerin adı ve miktarı kaydedilebilmelidir. | Bakım yönetimi | Saha personeli | Malzeme adı ve miktarı ilgili bakımda geri okunur. | DR-004, DR-013 | BR-002 | Planlandı | PDD-002 | TS-FR-035 |
| FR-036 | Bakıma fotoğraf eklenebilmelidir. | Bakım yönetimi | Saha personeli | Yüklenen fotoğraf ilgili bakım kaydında açılır. | DR-004, DR-014 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-036 |
| FR-037 | Bakım için müşteri imzası alınabilmelidir. | Bakım yönetimi | Saha personeli | Alınan imza doğru bakım kaydına bağlanır. | DR-004, DR-009 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-037 |
| FR-038 | Bakım sonuçları web uygulamasına aktarılabilmelidir. | Bakım yönetimi | Her iki rol | Mobilde kaydedilen sonuç webde aynı bakım kaydında görüntülenir. | DR-004, DR-012, DR-013 | BR-015 | Planlandı | PDD-002 | TS-FR-038 |
| FR-039 | Yetkili kullanıcı bakım geçmişini görüntüleyebilmelidir. | Bakım yönetimi | Her iki rol | Geçmiş kayıtları rol ve kayıt kapsamına göre görünür. | DR-004, DR-010 | BR-001, BR-002 | Planlandı | PDD-002 | TS-FR-039 |
| FR-040 | Yönetici şirketine ait arıza ve destek taleplerini görüntüleyebilmelidir. | Arıza ve destek | Şirket yöneticisi | Şirketin talepleri görünür ve diğer şirketlerin kayıtları erişime kapalıdır. | DR-010, DR-012 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-040 |
| FR-041 | Saha personeli kendisine atanmış arızaları görüntüleyebilmelidir. | Arıza ve destek | Saha personeli | Yalnızca atanmış arızalar liste ve detayda açılır. | DR-010, DR-012 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-041 |
| FR-042 | Arıza detayları ve ilişkili asansör bilgileri görüntülenebilmelidir. | Arıza ve destek | Her iki rol | Arıza detayında doğru arıza ve asansör bilgileri görünür. | DR-003, DR-011 | BR-001, BR-002 | Planlandı | PDD-002 | TS-FR-042 |
| FR-043 | Saha personeli müdahalelerini kaydedebilmelidir. | Arıza ve destek | Saha personeli | Müdahale ilgili arızanın işlem kayıtlarında görünür. | DR-010, DR-012 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-043 |
| FR-044 | Arıza öncesi ve sonrası fotoğraflar eklenebilmelidir. | Arıza ve destek | Saha personeli | İki fotoğraf doğru destek kaydında ve ilgili önce veya sonra bağlamında görülür. | DR-008 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-044 |
| FR-045 | Müdahale sonucu ve açıklamaları kaydedilebilmelidir. | Arıza ve destek | Saha personeli | Kaydedilen sonuç ve açıklamalar arıza detayında yeniden okunur. | DR-010, DR-012 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-045 |
| FR-046 | CRM destek talebi iş akışı korunmalıdır. | Arıza ve destek | Her iki rol | Mobil işlemler CRM tarafından tanımlanan akış ve geçişlerle uyumludur. | DR-010, DR-012 | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-FR-046 |
| FR-047 | Yönetici şirketinin müşterilerini görüntüleyebilmelidir. | Müşteri ve asansör | Şirket yöneticisi | Başka şirketin müşterisi listelenmez ve doğrudan erişim reddedilir. | DR-002, DR-003, DR-011 | BR-001, BR-002 | Planlandı | PDD-002 | TS-FR-047 |
| FR-048 | Yönetici müşteri detayından müşteriye bağlı asansörleri görüntüleyebilmelidir. | Müşteri ve asansör | Şirket yöneticisi | Müşteri detayında müşterinin asansörleri açılır. | DR-002, DR-003, DR-011 | BR-001, BR-002 | Planlandı | PDD-002 | TS-FR-048 |
| FR-049 | Yetkili kullanıcı asansör detayını ve mevcut fotoğrafları görebilmelidir. | Müşteri ve asansör | Her iki rol | Asansör bilgileri ve mevcut fotoğraflar müşteri veya operasyon detayından açılır. | DR-002, DR-003, DR-011 | BR-001, BR-002 | Planlandı | PDD-002 | TS-FR-049 |
| FR-050 | Personel yalnızca atandığı işlemlerle ilişkili müşteri ve asansör bilgilerine erişebilmelidir. | Müşteri ve asansör | Saha personeli | İlişkisiz müşteri ve asansör istekleri reddedilir. | DR-002, DR-003, DR-004, DR-005 | BR-002 | Planlandı | PDD-002 | TS-FR-050 |
| FR-051 | Kullanıcı telefon kamerasıyla fotoğraf çekebilmelidir. | Fotoğraf ve imza | Saha personeli | Çekilen fotoğraf, yetkili operasyon için eklenebilir. | DR-007, DR-008, DR-014 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-051 |
| FR-052 | Kullanıcı galeriden fotoğraf seçebilmelidir. | Fotoğraf ve imza | Saha personeli | Galeriden seçilen fotoğraf, yetkili operasyon için eklenebilir. | DR-007, DR-008, DR-014 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-052 |
| FR-053 | Fotoğraf yüklemesinde dosya türü ve boyutu doğrulanmalıdır. | Fotoğraf ve imza | Saha personeli | Kararlaştırılan tür veya boyut sınırını aşan yükleme backend tarafından reddedilir. | DR-007, DR-008, DR-014 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-053 |
| FR-054 | Fotoğraf ilgili operasyon kaydıyla ilişkilendirilmelidir. | Fotoğraf ve imza | Saha personeli | Fotoğraf yalnızca bağlı operasyon üzerinden erişilebilir. | DR-007, DR-008, DR-014 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-054 |
| FR-055 | Müşteri dokunmatik ekranda imza verebilmelidir. | Fotoğraf ve imza | Saha personeli | Müşterinin ekrana çizdiği imza ilgili işlem için alınır. | DR-009 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-055 |
| FR-056 | İmza ilgili bakım veya operasyonla ilişkilendirilmelidir. | Fotoğraf ve imza | Saha personeli | İmza sadece geçerli operasyon bağlantısıyla kaydedilir. | DR-009 | BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-056 |
| FR-057 | Fotoğraf ve imza yalnızca yetkili kullanıcılara sunulmalıdır. | Fotoğraf ve imza | Her iki rol | Yetkili kullanıcı içeriği görür, yetkisiz kullanıcı doğrudan erişemez. | DR-007, DR-008, DR-009, DR-011, DR-014 | BR-001, BR-002, BR-014 | Planlandı | PDD-002 | TS-FR-057 |
| FR-058 | Saha personeli yeni görev ataması bildirimlerini görebilmelidir. | Bildirimler | Saha personeli | Yeni atamanın bildirimi ilgili personele görünür. | DR-005 | BR-002 | Planlandı | PDD-002 | TS-FR-058 |
| FR-059 | Saha personeli görev onayı ve düzeltme bildirimlerini görebilmelidir. | Bildirimler | Saha personeli | Her iki olayın bildirimi ilgili personele görünür. | DR-005, DR-010 | BR-002, BR-011 | Planlandı | PDD-002 | TS-FR-059 |
| FR-060 | Yönetici onay bekleyen işlem bildirimlerini görebilmelidir. | Bildirimler | Şirket yöneticisi | Yönetici yalnızca şirketindeki bekleyen işlemlerin bildirimini görür. | DR-005 | BR-001 | Planlandı | PDD-002 | TS-FR-060 |
| FR-061 | Kullanıcı kendi profilini görüntüleyebilmelidir. | Profil | Her iki rol | Kullanıcının kimliğiyle eşleşen profil görüntülenir. | DR-001 | BR-003, BR-006 | Planlandı | PDD-002 | TS-FR-061 |
| FR-062 | Kullanıcı izin verilen profil alanlarını güncelleyebilmelidir. | Profil | Her iki rol | İzinli alan değişir ve korunan alan değiştirilmez. | DR-001 | BR-003, BR-006 | Planlandı | PDD-002 | TS-FR-062 |
| FR-063 | Kullanıcı parolasını güvenli biçimde değiştirebilmelidir. | Profil | Her iki rol | Geçerli değişiklik sonrası yeni parola çalışır ve eski parola kabul edilmez. | DR-001 | BR-003, BR-006 | Planlandı | PDD-002 | TS-FR-063 |
| FR-064 | Yönetici şirketindeki personeli görüntüleyebilmelidir. | Personel | Şirket yöneticisi | Personel listesinde yalnızca yöneticinin şirketine ait hesaplar görünür. | DR-001, DR-010, DR-011 | BR-001, BR-004 | Planlandı | PDD-002 | TS-FR-064 |
| FR-065 | Yönetici şirketindeki personelin saha işlemlerini takip edebilmelidir. | Personel | Şirket yöneticisi | Yetkili yönetici saha işleminde işlemi yapan personeli ve işlem zamanını görür. | DR-001, DR-010, DR-011 | BR-001, BR-004 | Planlandı | PDD-002 | TS-FR-065 |

## Fonksiyonel olmayan gereksinimler

| Kimlik | Açıklama | Modül | Kullanıcı rolü | Kabul kriteri | İlişkili veri gereksinimi | İlişkili iş kuralı | Durum | PDD | Test senaryosu |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| NFR-001 | Flutter ve Spring Boot katmanları PDD-001 mimarisine uymalıdır. | Mimari | Her iki rol | Bağımlılık yönleri ve katman görevleri mimari incelemede doğrulanır. | — | — | Planlandı | PDD-002 | TS-NFR-001 |
| NFR-002 | Mobil uygulama Android cihazlarda çalışmalıdır. | Platform | Her iki rol | Desteklenecek Android yapılandırmalarında uygulama kurulur ve temel akışlar açılır. | — | — | Planlandı | PDD-002 | TS-NFR-002 |
| NFR-003 | Arayüz farklı mobil ekran boyutlarına uyum sağlamalıdır. | Arayüz | Her iki rol | Farklı ekran boyutlarında temel işlemler taşma olmadan kullanılabilir. | — | — | Planlandı | PDD-002 | TS-NFR-003 |
| NFR-004 | Frontend PostgreSQL'e doğrudan bağlanmamalıdır. | Mimari | Her iki rol | Mobil bağlantı ve bağımlılık incelemesinde doğrudan PostgreSQL erişimi bulunmaz. | DR-012 | — | Planlandı | PDD-002 | TS-NFR-004 |
| NFR-005 | Veri iletişimi REST API üzerinden yapılmalıdır. | Mimari | Her iki rol | Mobil veri okuma ve yazma çağrılarının REST sözleşmelerini kullandığı doğrulanır. | DR-012 | — | Planlandı | PDD-002 | TS-NFR-005 |
| NFR-006 | Üretim iletişimi HTTPS üzerinden yapılmalıdır. | İletişim güvenliği | Her iki rol | Üretim istemcisi veriyi yalnızca HTTPS üzerinden gönderip alır. | — | — | Planlandı | PDD-002 | TS-NFR-006 |
| NFR-007 | Kullanıcı parolaları açık metin olarak saklanmamalıdır. | Kimlik güvenliği | Her iki rol | Saklama incelemesinde açık metin parola bulunmaz. | DR-001 | — | Planlandı | PDD-002 | TS-NFR-007 |
| NFR-008 | Mobil oturum bilgileri güvenli cihaz depolamasında tutulmalıdır. | Oturum güvenliği | Her iki rol | Oturum verileri cihazın güvenli depolama mekanizması üzerinden saklanır. | DR-001 | — | Planlandı | PDD-002 | TS-NFR-008 |
| NFR-009 | Kimlik doğrulama ve yetkilendirme backend tarafından yapılmalıdır. | Yetkilendirme | Her iki rol | Kimliksiz veya yetkisiz istek korumalı işlemi gerçekleştiremez. | DR-001 | BR-003, BR-004, BR-005 | Planlandı | PDD-002 | TS-NFR-009 |
| NFR-010 | Şirketler arasında veri izolasyonu sağlanmalıdır. | Veri izolasyonu | Her iki rol | Bir şirket hesabı diğer şirketin kayıtlarını okuyamaz ve değiştiremez. | DR-011 | BR-001, BR-004, BR-005 | Planlandı | PDD-002 | TS-NFR-010 |
| NFR-011 | Kullanıcıya yalnızca yetkili olduğu kayıtlar sunulmalıdır. | Yetkilendirme | Her iki rol | Yetkisiz liste ve detay isteklerinde kapsam dışı veri dönmez. | DR-004, DR-005, DR-011 | BR-001, BR-002 | Planlandı | PDD-002 | TS-NFR-011 |
| NFR-012 | Hatalı ve eksik girişler frontend ve backend tarafından doğrulanmalıdır. | Doğrulama | Her iki rol | Aynı hatalı giriş arayüzde işaretlenir ve doğrudan API isteği de reddedilir. | — | — | Planlandı | PDD-002 | TS-NFR-012 |
| NFR-013 | Ağ hataları anlaşılır mesajlarla gösterilmelidir. | Arayüz | Her iki rol | Bağlantı kesildiğinde kullanıcı ne olduğunu açıklayan bir mesaj görür. | — | — | Planlandı | PDD-002 | TS-NFR-013 |
| NFR-014 | Veri yüklenirken yükleme durumu gösterilmelidir. | Arayüz | Her iki rol | Geciken yanıt sırasında yükleme durumu görünür ve işlem bitince kapanır. | — | — | Planlandı | PDD-002 | TS-NFR-014 |
| NFR-015 | Boş sonuç durumları uygun biçimde gösterilmelidir. | Arayüz | Her iki rol | Başarılı boş yanıt, boş veri durumu olarak sunulur. | — | — | Planlandı | PDD-002 | TS-NFR-015 |
| NFR-016 | Başarısız işlem başarılı olarak gösterilmemelidir. | Arayüz | Her iki rol | Backend reddi veya ağ hatası sonrası başarı bildirimi gösterilmez. | — | — | Planlandı | PDD-002 | TS-NFR-016 |
| NFR-017 | Eşzamanlı güncellemelerde mevcut sürüm kontrol mekanizmaları dikkate alınmalıdır. | Veri tutarlılığı | Her iki rol | Aynı kayda çakışan güncelleme, ilgili CRM kayıt türünün sürüm kontrol davranışına uygun ele alınır. | DR-012 | BR-015 | Planlandı | PDD-002 | TS-NFR-017 |
| NFR-018 | Hassas bilgiler uygulama loglarına yazılmamalıdır. | Günlükleme | Her iki rol | Başarı ve hata loglarında parola, token veya hassas kişisel veri bulunmaz. | DR-001, DR-009, DR-014 | — | Planlandı | PDD-002 | TS-NFR-018 |
| NFR-019 | Fotoğraf, imza ve kişisel verilerin işlenmesinde KVKK gereksinimleri dikkate alınmalıdır. | Kişisel veriler | Her iki rol | Gelecekteki veri işleme tasarımı, belirlenen KVKK gereksinimlerine göre gözden geçirilir. | DR-001, DR-008, DR-009, DR-014 | BR-014 | Planlandı | PDD-002 | TS-NFR-019 |
| NFR-020 | Geliştirilen işlevler test edilebilir olmalıdır. | Test edilebilirlik | Her iki rol | İşlevin kabul kriteri kontrollü bir test ortamında doğrulanabilir. | — | — | Planlandı | PDD-002 | TS-NFR-020 |
| NFR-021 | PDD promptları özgün halleriyle saklanmalıdır. | Dokümantasyon | Uygulanmaz | Arşiv dosyası verilen promptun içeriğiyle eşleşir. | — | — | Tamamlandı (PDD-002 arşivi) | PDD-002 | TS-NFR-021 |

## Veri gereksinimleri

| Kimlik | Açıklama | Modül | Kullanıcı rolü | Kabul kriteri | İlişkili veri gereksinimi | İlişkili iş kuralı | Durum | PDD | Test senaryosu |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DR-001 | Hesap, rol ve organizasyon ilişkileri korunmalıdır. | Kimlik ve organizasyon | Her iki rol | Hesabın organizasyonu ve atanmış rolleri ilgili CRM kayıtlarına bağlanır. | — | BR-001, BR-003, BR-004 | Planlandı | PDD-002 | TS-DR-001 |
| DR-002 | Her müşteri ilgili şirkete ait olmalıdır. | Müşteri | Her iki rol | Müşteri kaydı tek bir geçerli şirket ilişkisiyle okunur. | — | BR-001, BR-015 | Planlandı | PDD-002 | TS-DR-002 |
| DR-003 | Her asansör ilgili müşteriye bağlı olmalıdır. | Asansör | Her iki rol | Asansörden müşteriye ve müşterinin şirketine ulaşılır. | — | BR-001, BR-015 | Planlandı | PDD-002 | TS-DR-003 |
| DR-004 | Bakım kaydı müşteri, asansör ve teknisyenle ilişkilendirilmelidir. | Bakım | Her iki rol | Bakım detayında üç ilişki de doğrulanır. | — | BR-002, BR-015 | Planlandı | PDD-002 | TS-DR-004 |
| DR-005 | Görev kendi şirketiyle ve atama yapıldığında atanmış kullanıcıyla ilişkilendirilmelidir. | Görev | Her iki rol | Atanmış görevden doğru şirket ve kullanıcıya ulaşılır. | — | BR-001, BR-002, BR-015 | Planlandı | PDD-002 | TS-DR-005 |
| DR-006 | Görev kontrol listesi maddeleri ilgili göreve bağlanmalıdır. | Görev | Her iki rol | Her madde kendi görevi altında okunur. | — | BR-009, BR-015 | Planlandı | PDD-002 | TS-DR-006 |
| DR-007 | Görev dosyaları ilgili göreve bağlanmalıdır. | Görev | Her iki rol | Dosya yalnızca bağlı görev kapsamında bulunur. | — | BR-014 | Planlandı | PDD-002 | TS-DR-007 |
| DR-008 | Arıza fotoğrafları ilgili destek kaydına bağlanmalıdır. | Arıza | Her iki rol | Her fotoğraf kendi destek kaydı altında bulunur. | — | BR-014 | Planlandı | PDD-002 | TS-DR-008 |
| DR-009 | İmza kaydı ilgili operasyona bağlanmalıdır. | Fotoğraf ve imza | Her iki rol | Operasyon ilişkisi olmayan imza kaydı kabul edilmez. | — | BR-014 | Planlandı | PDD-002 | TS-DR-009 |
| DR-010 | İşlem geçmişinde işlemi yapan kullanıcı ve işlem zamanı tutulmalıdır. | İşlem geçmişi | Her iki rol | Geçmiş kaydında işlemi yapan kişi ve zaman doğrulanır. | — | BR-012 | Planlandı | PDD-002 | TS-DR-010 |
| DR-011 | Şirketler arasında geçersiz veri ilişkileri oluşturulmamalıdır. | Veri izolasyonu | Her iki rol | Farklı şirketlere ait ilişkili kayıtların eşleştirilmesi reddedilir. | — | BR-001, BR-004, BR-005, BR-015 | Planlandı | PDD-002 | TS-DR-011 |
| DR-012 | Web ve mobil aynı iş kaydı için çakışan kopyalar oluşturmamalıdır. | CRM entegrasyonu | Her iki rol | Mobilde güncellenen iş kaydı web üzerinden aynı kayıt olarak izlenir. | — | BR-015 | Planlandı | PDD-002 | TS-DR-012 |
| DR-013 | Bakım kontrol listesi, işlem, sorun, teknisyen notu ve malzeme adı ile miktarı bakım kapsamında tutulabilmelidir. | Bakım | Her iki rol | Girilen bakım verileri ilgili bakım kaydı üzerinden geri okunur. | — | BR-015 | Planlandı | PDD-002 | TS-DR-013 |
| DR-014 | Bakım fotoğrafı ilgili bakım kaydıyla ilişkilendirilmelidir. | Bakım | Her iki rol | Yetkili kullanıcı fotoğrafı bağlı bakım kaydından açar. | — | BR-014 | Planlandı | PDD-002 | TS-DR-014 |

## İş kuralları

| Kimlik | Açıklama | Modül | Kullanıcı rolü | Kabul kriteri | İlişkili veri gereksinimi | İlişkili iş kuralı | Durum | PDD | Test senaryosu |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| BR-001 | Yönetici yalnızca kendi şirketinin verilerini yönetebilir. | Yetkilendirme | Şirket yöneticisi | Başka şirkete ait kayıt okuma ve değiştirme istekleri reddedilir. | DR-001, DR-011 | — | Tenant altyapısı doğrulandı, iş modülleri bekliyor | PDD-002, PDD-005 | TS-BR-001 |
| BR-002 | Saha personeli yalnızca kendisine atanmış operasyonlara erişebilir ve görev atayamaz. | Yetkilendirme | Saha personeli | Başka atamayı okuma ve kendine ya da başka bir kullanıcıya atama istekleri reddedilir. | DR-004, DR-005 | — | Rol altyapısı doğrulandı, atama kontrolleri bekliyor | PDD-002, PDD-005 | TS-BR-002 |
| BR-003 | Kullanıcı rolü backend tarafından doğrulanmalıdır. | Yetkilendirme | Her iki rol | İstemciden bildirilen rol yetkiyi değiştirmez. | DR-001 | — | Backend mock ile doğrulandı | PDD-002, PDD-005 | TS-BR-003 |
| BR-004 | Şirket kimliği güvenilir oturum bilgisinden belirlenmelidir. | Yetkilendirme | Her iki rol | İşlem şirketi doğrulanmış oturum kapsamından alınır. | DR-001, DR-011 | — | Backend doğrulandı | PDD-002, PDD-005 | TS-BR-004 |
| BR-005 | İstekteki şirket kimliği tek başına yetkilendirme amacıyla kullanılamaz. | Yetkilendirme | Her iki rol | Şirket kimliği değiştirilmiş istek ek erişim kazanmaz. | DR-001, DR-011 | — | Backend doğrulandı | PDD-002, PDD-005 | TS-BR-005 |
| BR-006 | Pasif kullanıcı işlem yapamaz. | Kimlik doğrulama | Her iki rol | Pasif hesabın korumalı işlem isteği reddedilir. | DR-001 | — | Backend mock ile doğrulandı | PDD-002, PDD-005 | TS-BR-006 |
| BR-007 | Mobil erişimi kapalı saha personeli mobil sisteme erişemez. | Kimlik doğrulama | Saha personeli | Mobil erişimi kapalı hesaba korumalı veri sunulmaz. | DR-001 | — | Backend mock ile doğrulandı | PDD-002, PDD-005 | TS-BR-007 |
| BR-008 | Durum değişiklikleri mevcut CRM görev akışına uymalıdır. | Görev | Her iki rol | CRM tarafından izin verilmeyen geçiş uygulanmaz. | DR-005 | — | Planlandı | PDD-002 | TS-BR-008 |
| BR-009 | Zorunlu kontrol maddeleri tamamlanmadan görev onaya gönderilemez. | Görev | Her iki rol | Eksik zorunlu madde varsa görev onay bekliyor durumuna geçmez. | DR-006 | — | Planlandı | PDD-002 | TS-BR-009 |
| BR-010 | Saha personeli görevini yönetici adına onaylayamaz. | Görev | Saha personeli | Saha personelinin onay isteği reddedilir. | DR-005 | — | Planlandı | PDD-002 | TS-BR-010 |
| BR-011 | Düzeltmeye gönderilen işlem yetkili saha personelince yeniden düzenlenebilir. | Görev | Saha personeli | Atanmış personel düzeltmeyi kaydedebilir ve yeniden onaya gönderebilir. | DR-005, DR-006 | — | Planlandı | PDD-002 | TS-BR-011 |
| BR-012 | Görev durum değişiklikleri geçmişe kaydedilmelidir. | İşlem geçmişi | Her iki rol | Geçerli her değişiklik için kullanıcı ve zaman geçmişte görünür. | DR-005, DR-010 | — | Planlandı | PDD-002 | TS-BR-012 |
| BR-013 | Tamamlanan ve kapatılan kayıtlar mevcut CRM kurallarına göre değiştirilebilir. | Saha operasyonu | Her iki rol | CRM kurallarının yasakladığı değişiklik uygulanmaz. | DR-005, DR-012 | — | Planlandı | PDD-002 | TS-BR-013 |
| BR-014 | Fotoğraf ve imza ilişkili kayıt olmadan saklanamaz. | Fotoğraf ve imza | Her iki rol | Geçerli operasyon ilişkisi olmayan yükleme reddedilir. | DR-007, DR-008, DR-009, DR-014 | — | Planlandı | PDD-002 | TS-BR-014 |
| BR-015 | Web ve mobil arasında veri tutarlılığı korunmalıdır. | CRM entegrasyonu | Her iki rol | Aynı iş kaydı iki kanalda tutarlı görünür. | DR-011, DR-012 | — | Planlandı | PDD-002 | TS-BR-015 |

## PDD-007-A CRM test hesabı doğrulamaları

| İlgili gereksinimler | Testler | Durum |
| --- | --- | --- |
| DR-001, BR-003, BR-006, BR-007 | TC-007A-01–08, TC-007A-11 | Yönetici, kuruluş ve hedef e-posta için canlı ön kontroller yapıldı. Hesap oluşturma ve giriş testleri bekliyor. |
| DR-011, BR-001, BR-004, BR-005 | TC-007A-09 | CRM tenant kapsamı kaynak kod ve canlı şemadan incelendi. |
| DR-001, DR-012 | TC-007A-10, TC-007A-12 | Mobil kullanıcı tablosu salt okunur doğrulandı. Oluşturma tekrarı bekliyor. |
| NFR-021 | Prompt arşivi | Ek ve arşivlenen promptun SHA-256 değerleri eşleşti. |

[Test sonuçları](modules/authentication/12-field-personnel-creation-test-results.md)

## PDD-007-A-V01 CRM hesabı ve mobil giriş doğrulaması

| İlgili gereksinimler | Durum | Kanıt |
| --- | --- | --- |
| DR-001, BR-003, BR-006, BR-007 | FAIL / BLOCKED | CRM'de hedef personel kaydı bulunmadı. Hesaba özgü yetki ve erişim kontrolleri bekliyor. |
| DR-011, BR-001, BR-004, BR-005 | PASS / BLOCKED | Mevcut yönetici kuruluş eşleşmesi ve CRM rol modeli doğrulandı. Personel bağlantısı bekliyor. |
| DR-001, DR-012 | PASS | Mobil kullanıcı, organizasyon, rol atama, oturum ve cihaz tabloları boş. İki mobil rol mevcut. |
| NFR-016, BR-003 | PASS / BLOCKED | Kontrollü 503 ve Flutter hata eşlemesi doğrulandı. Bildirilen denemeyle log eşleşmesi yok. |

[Doğrulama sonuçları](modules/authentication/13-field-personnel-verification-results.md)

## PDD-007-A-R01 CRM hesabı oluşturma

| İlgili gereksinimler | Testler | Durum |
| --- | --- | --- |
| DR-001, BR-003, BR-006, BR-007 | TC-007A-01–08, TC-007A-11 | PASS. Aktif mobil hesap oluşturuldu. CRM web girişi reddedildi. |
| DR-011, BR-001, BR-004, BR-005 | TC-007A-09 | PASS. Yönetici ve personel aynı kuruluşa bağlı. |
| DR-001, DR-012 | TC-007A-10, TC-007A-12 | PASS. Mobil kullanıcı tablosu boş ve tekrar isteği CRM'de ikinci kayıt oluşturmadı. |

[Revizyon test sonuçları](modules/authentication/14-field-personnel-creation-revision-results.md)

## PDD-007-B bağımsız kimlik doğrulama

| İlgili gereksinimler | Testler | Durum |
| --- | --- | --- |
| DR-001, BR-003, BR-006, BR-007 | TC-007B-01–14, TC-007B-17–19, TC-007B-22, TC-007B-24 | Yerel sağlayıcı gerçek PostgreSQL ve BCrypt ile yalıtılmış testlerde doğrulandı. |
| DR-011, BR-001–005 | TC-007B-15–16 | Saha rolü ve tenant kapsamı dışı işlemler reddedildi. |
| NFR-016, NFR-020 | TC-007B-20–21, TC-007B-23 | Flutter rol yönlendirmesi, çıkış ve oturum geri yükleme testleri geçti. |

CRM kapalıyken iki kalıcı yerel test hesabıyla giriş, profil ve çıkış API çağrıları doğrulandı. CRM entegrasyonu mobil modüller tamamlanana kadar ertelendi. [Mimari karar](architecture/02-independent-development-decision.md) · [Yerel giriş testleri](modules/authentication/17-local-authentication-test-results.md)

## PDD-008 izlenebilirliği

| Gereksinim | Kapsam | Doğrulama |
| --- | --- | --- |
| FR-005–FR-007, FR-061 | Saha personeli ana sayfası, yönetici için geçici ekran, mevcut oturum ve güvenli çıkış | PDD-008 senaryoları 1–4, 25–26 |
| FR-009–FR-011, FR-015, FR-025, BR-001–BR-002 | Saha personelinin gerçek, şirket ve kişi kapsamlı özeti | PDD-008 senaryoları 5–13, 15–17, 28, 30 |
| FR-029–FR-031 | Yaklaşan bakım ön izlemesi | PDD-008 senaryo 14 |
| FR-058–FR-059 | Okunmamış bildirim rozeti | PDD-008 senaryo 29 |
| NFR-003, NFR-013–NFR-016 | Responsive kabuk, yükleme, boş, hata ve tekrar deneme | PDD-008 senaryoları 18–24, 27 |
| NFR-021 | Özgün prompt arşivi | Ek dosya ile arşiv SHA-256 eşleşmesi |

## PDD-009 kapsamı

| Gereksinim | Teslim edilen kapsam | Kanıt |
| --- | --- | --- |
| FR-009–FR-011, FR-015, FR-025, FR-027, BR-002, BR-008 | Saha personeline atanmış görev listesi, ana sayfa bağlantıları, gerçek durum ve öncelik | Backend ve Flutter testleri |
| FR-017, FR-029–FR-031, FR-041, FR-050, DR-005, DR-006 | Birleşik filtreler, yetkili referanslar, planlanan tarih ve bakım ilerlemesi | PostgreSQL senaryoları ve manuel kontrol listesi |
| NFR-009–NFR-012, DR-011 | JWT, rol, şirket ve atama kapsamı, parametre doğrulaması | PostgreSQL entegrasyon testleri |
| NFR-003, NFR-013–NFR-016, NFR-020–NFR-021 | Dar ekran, yükleme, hata, boş sonuç, test ve özgün arşiv | Flutter testleri ve SHA-256 eşleşmesi |

[PDD-009 gereksinimleri](modules/tasks/01-task-list-requirements.md) · [Test sonuçları](modules/tasks/06-task-list-test-results.md) · [Manuel doğrulama](modules/tasks/07-task-list-manual-verification-checklist.md)

## PDD-006-R01 kapsamı

[PDD-033.01](prompts/033-01-session-policy.md) ile FR-001–FR-007 için soğuk başlangıçta eski tokenlar temizlenir ve boş giriş formu gösterilir. PDD-028.7 otomatik giriş kuralı kaldırıldı. PDD-028.8 arka plan doğrulaması korunur. Yeni davranışın test ve manuel kabulü bekliyor.

| Gereksinim | Revizyon | Kanıt |
| --- | --- | --- |
| FR-001–FR-005, BR-003–BR-004 | Soğuk açılışta giriş formu ve geçerli parola sonrasında rol yönlendirmesi | Giriş widget testleri |
| FR-006–FR-007, NFR-007–NFR-008 | Önceki tokenların temizlenmesi, çevrimdışı çıkış, çalışan oturumda yenileme | Repository ve widget testleri |
| FR-009, FR-015, FR-017 | Arka plandan dönüşte görev filtresi korunur, yeni kullanıcıya önceki profil ve filtre aktarılmaz | Ana sayfa ve Görevlerim regresyon testleri |
| NFR-016, NFR-018, NFR-020–NFR-021 | Çevrimdışı başlangıç, güvenli depolama, otomatik test ve özgün prompt | Test sonuçları ve SHA-256 eşleşmesi |

[PDD-006-R01 sonuçları](modules/authentication/18-login-and-session-behavior-revision.md)

## PDD-010 kapsamı

| Gereksinim | Teslim edilen kapsam | Kanıt |
| --- | --- | --- |
| FR-015–FR-016, FR-024–FR-025, FR-027, BR-002, DR-005 | Atanmış görevin ayrıntısı, geçmişi, durum ve önceliği | PostgreSQL ve Flutter doğrulaması |
| FR-018, BR-008, BR-012 | Atanmış görevin sunucu saatinde tek sefer başlatılması ve atomik geçmiş | Eşzamanlı istek ve rollback testleri |
| FR-029–FR-031, FR-041–FR-042, FR-050, DR-006 | Bakım ilerlemesi ve yetkili müşteri/asansör referansları | API ve Flutter testleri |
| NFR-009–NFR-016, NFR-020–NFR-021 | İzolasyon, doğrulama, dar ekran, hata durumları ve PDD arşivi | Test sonuçları ve manuel kontrol listesi |

[PDD-010 test sonuçları](modules/tasks/13-task-detail-test-results.md) · [Manuel doğrulama](modules/tasks/14-task-detail-manual-verification-checklist.md)

## PDD-011 kapsamı

| Gereksinim | Uygulama | Doğrulama |
| --- | --- | --- |
| FR-018–FR-019, FR-029–FR-032, BR-009 | Başlat/Devam Et bağlantısı, görev süresi, atanmış kontrol listesi ve hazır olma doğrulaması | Backend entegrasyon ve Flutter testleri |
| FR-033–FR-034, DR-010, DR-013 | Bakım işlemleri, notlar, uygunsuzluk ve ek müdahale taslağı | Kalıcı taslak, sürüm ve uygunsuzluk geçmişi testleri |
| FR-035–FR-036 | Malzeme ve fotoğraf özeti | Manuel doğrulama |
| DR-011, BR-001–BR-002, BR-013 | Organizasyon, mevcut atama ve yazılabilir görev durumu | Backend entegrasyon testleri |

[PDD-011 test sonuçları ve manuel doğrulama](modules/maintenance/06-maintenance-test-results.md)

## PDD-012 kapsamı

| Gereksinim | Uygulama ve doğrulama |
| --- | --- |
| FS-001–FS-002 | Görev Detayı, saha formu ve kalıcı taslak. Arıza ve arızasız servis entegrasyon testleri. |
| FS-003–FS-004 | Son kontrol türleri ve güvenlik sınıflandırması. Gerçekleştirilemedi, eksik sınıflandırma ve kısıtlayıcı öneri testleri. |
| FS-005–FS-006, DR-011, BR-001–BR-002 | Şirket ve atama kapsamı, V5, gerçek başlangıç, yerel kimlikler ve taslak sürümü. API ve PostgreSQL testleri. |

[PDD-012 gereksinimleri](modules/fault-service/02-fault-service-requirements.md) · [Test sonuçları](modules/fault-service/06-fault-service-test-results.md)

## PDD-012-B kapsamı

| Gereksinim | Uygulama ve doğrulama |
| --- | --- |
| FS-001, FS-005, BR-001–BR-002 | Yöneticiye atanmış arıza ve servis kontrolü için ayrı liste, başlatma, detay ve geçmiş uçları. Başka atama ve başka organizasyon API testleri. |
| FS-002–FS-004 | Ortak taslak ve güvenlik doğrulamaları, kapalı görev ve çelişkili güvenlik önerisi entegrasyon testleri. |
| FS-001 | Yönetici oturumundan iki görev türünde başlat ve devam et widget testleri. Genel görev ve bakım regresyonları. |

[PDD-012-B onayı](prompts/012-B-company-admin-field-operation-authorization.md)

[Test sonuçları](modules/dashboard/05-dashboard-test-results.md) · [Görsel doğrulama](modules/dashboard/06-dashboard-visual-verification.md)

## PDD-015 kapsamı

| Kaynak | Ekran ve API | Veri | Otomatik kanıt |
|---|---|---|---|
| 013 §7–23, 29–38 | AttachmentScreen, AttachmentProvider, attachments | gorev_dosyalari | attachments_test.dart |
| 013 §24–28 | AttachmentServiceImpl, content, preview | saha_fotograflari, saha_belgeleri | FileContentTests, concurrentUploadsRespectTaskLimit |
| 013 §30–33 | AttachmentCleanup, PATCH ve DELETE | kanit_zorunlu, gorev_islem_gecmisi | taskFilesAreScopedAndRetrySafe |
| 014 §12–21 | MaterialManagementScreen, GET/PUT materials | malzeme_katalogu, kullanilan_malzemeler, gorev_malzeme_durumu | materialStatusNeedsAndDecimals, MaterialQuantityTests |
| 014 §22–30 | MaterialEntryForm, MaterialServiceImpl | parca_degisimleri, parca_serileri, parca_fotograflari | concurrentSerialInstallAndRetry, replacementPhotosAndVersionStayScoped |
| 014 §31–39 | MaterialRepository, PUT materials | malzeme_ihtiyaclari, malzeme_gecmisi | materialStatusNeedsAndDecimals |
| 014 §40–47 | MaterialManagementProvider ve iki işlem formu | Görev görünümü | material_management_test.dart, manuel dönüş kabulü |

[Doğrulama sınırları](modules/015-validation.md)

## PDD-016

| Senaryo | Kod | Doğrulama |
|---|---|---|
| 1–3 Türkçe giriş ve dil | main.dart, TaskListScreen | login_screen_test.dart, task_list_test.dart, manuel klavye |
| 4–7, 12–14 Görev ve Unicode araması | TaskServiceImpl, TaskRepository.normalize, turkish_search.dart | TaskServiceTests, AuthenticationIntegrationTests, turkish_search_test.dart |
| 8–10, 20 Özgün açıklamalar | ApiClient, AttachmentApi, AttachmentProvider, AttachmentRepository | AuthenticationIntegrationTests, attachments_test.dart, manuel PDF ve form kabulü |
| 11 Malzeme ve seçici | MaterialManagementProvider, MaterialManagementScreen | material_management_test.dart, manuel katalog |
| 15 Boş sonuç | TaskListScreen | task_list_test.dart |
| 16–17 Özel biçimler | LoginValidators, material_management_provider.dart | login_screen_test.dart, material_management_test.dart, MaterialQuantityTests |
| 18 Yetki | DashboardRepository.ASSIGNED, TaskRepository | AuthenticationIntegrationTests |
| 19 Regresyon | Görev, bakım, arıza ve yönetici ekranları | task_detail_test.dart, maintenance_screen_test.dart, fault_service_screen_test.dart, admin_field_operations_test.dart |

[Veritabanı ve test sonuçları](modules/turkish-language-support/04-test-results.md) · [Manuel kabul](modules/turkish-language-support/05-manual-acceptance.md)
