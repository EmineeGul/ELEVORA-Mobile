# PDD-020 test ve doğrulama sonuçları

19 Aralık 2026 tarihinde son kod üzerinde çalıştırıldı. Toplam 160 otomatik test geçti.

| Komut | Sonuç |
| --- | --- |
| mvn verify | 56 başarılı, 0 hata, 0 başarısız, 0 atlanan |
| flutter analyze | Sorun bulunmadı |
| flutter test | 104 başarılı |
| git diff --check | Geçti |

PostgreSQL 17 geçici kümesinde boş elevora_auth_test veritabanına V1–V10 uygulandı. Ayrı elevora_delivery_upgrade_test veritabanında V8 sonrası V9 ve V10 doğrulandı. Yerel mobil veritabanına test verisi eklenmedi.

## Backend senaryoları

B numaraları ana prompt §43 sırasındadır. Tek test metodu birden fazla koşulu denetleyebilir.

| Senaryo | Test ve karşılığı |
| --- | --- |
| B1–3 | personalHistoryFiltersCountsAndPages kendi görevi ve aynı şirketten diğer kullanıcıyı ayırır. workflowLocksSnapshotsAndPreservesWorkingTime başka şirket, personel ve görev devrini sınar |
| B4–5 | workflowLocksSnapshotsAndPreservesWorkingTime bekleyen ve iade edilen kartı, Yeni bilgisini ve devam eden revizyonu denetler |
| B6–10 | personalHistoryFiltersCountsAndPages iptal, kapalı görev ve sayaçları sınar. workflowLocksSnapshotsAndPreservesWorkingTime iki gönderimli tek tamamlanmış görevi sayar |
| B11–13 | Türkçe İŞ-ÇAĞRI numarası is-cagri ile, rapor numarası SR- ile bulunur |
| B14–18 | Tarih dışında sonuç, ters tarih, görev türü, durum, müşteri, asansör, dört sıralamada ayrı sayfalar, boyut sınırı, eski revision ve imza filtreleri |
| B19–20 | Zaman çizelgesinde artan zaman ve iki ayrı gönderim kontrol edilir. Olaysız iptal kaydında boş geçmiş döner |
| B21–22 | deliveryValidatesSignatureAccessAndReportHistory iki iadenin açıklamalarını, iş akışı testi iade ve onay sırasını doğrular |
| B23–24 | İlk gönderim sürüm 1, yeni gönderim sürüm 2. Tarihsel imza durumu ve raporlar son taslaktan ayrı okunur |
| B25–28 | Yetkisiz revizyon, teknisyen onayı, tamamlanmış görev değişikliği ve iptalden revizyon reddedilir |
| B29–31 | deliveryValidatesSignatureAccessAndReportHistory SIGNED ve INVALID sonuçlarını, iş akışı testi UNSIGNED durumunu doğrular |
| B32–35 | Yetkili PDF yanıtı PDFBox ile tekrar açılır. Başka şirket, personel, yanlış gönderim, eski karar ve devir denetlenir. Bekleyen, iade ve onay metinleri ile sürümler karşılaştırılır |
| B36 | ReportPdfTests en az üç sayfa, Türkçe harfler, uzun tek sözcük, 95 tekrar, son satır, kritik kontrol, parça ve görsel yokluğunu doğrular |
| B37–38 | Önceki sayaç, onay, servis raporu, imza, dosya, oturum, bakım ve arıza testleri tam pakette çalıştırıldı |

## Flutter senaryoları

F numaraları ana prompt §44 sırasındadır. approval_history_test.dart ve approval_pdf_test.dart yeni senaryoları kapsar.

| Senaryo | Kontrol |
| --- | --- |
| F1 | Oturumlu repository ve görev ekranı, izole MockMvc testinden gelen liste, rapor ve değerlendirme JSON yanıtları ile çalıştırıldı |
| F2–4 | İstatistik sayıları, karta dokunma, koşullu uyarı ve düzeltme filtresi |
| F5–7 | Türkçe arama, gecikme ve sekmenin ortak filtreyi değiştirmesi |
| F8–11 | Alt pencere, son yedi gün, müşteri seçimi, temizleme, sıralama, sayfalama ve revision taşıma |
| F12–15 | Dört durumun kartları ve izin verilen işlemler 320 × 640 boyutunda kontrol edildi |
| F16–17 | Geç yüklenen geçmiş, tek bölümde hata ve tekrar deneme, değerlendirme ve gerekçe |
| F18–19 | Açık onay öncesi çağrı yapılmaması, görev nesnesinin üst ekrana dönmesi ve revizyon hatası |
| F20–21 | Salt okunur sürümlü rapor, geçerli, geçersiz ve imzasız etiketler |
| F22 | PDF başarı, iptal ve hata mesajı. Yerel HTTP testinde karar ve yetki başlığı ile eksik gövdenin reddi. Dosya seçici testinde URI sonucu beklenir |
| F23–25 | Boş liste, bağlantı hatası, tekrar deneme ve aşağı çekerek yenileme |
| F26–28 | Dar ekran, beş sekmeli kabuk ve yönetici onay eylemlerinin bulunmaması |

## Tekrar çalıştırma ve sınırlar

Önce yalnız izole veritabanlarına işaret eden AUTH_TEST_DB_URL, AUTH_TEST_DB_USER ve DELIVERY_UPGRADE_DB_URL ile backend dizininde mvn verify çalıştırılır. Flutter paketinden önce backend/target/approval-history-contract.json oluştuğu kontrol edilir. Bu dosya gerçek kullanıcı bilgisi, imza resmi veya oturum anahtarı içermeyen sentetik HTTP yanıtlarından oluşur. Flutter tek başına çalıştırılırsa bu dosya yokken yerleşik test verisi kullanılır.

Frontend dizininde flutter analyze ve flutter test çalıştırılır. Widget testleri kontrollü taşıma katmanı kullanır. Gerçek Android belge yöneticisi, fiziksel dokunma, cihazdaki PDF okuyucu ve uçtan uca saha kabulü [manuel kontrol](09-manual-acceptance.md) gerektirir.
