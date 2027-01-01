# PDD-037.01 – Teknisyen performans altyapı analizi

**Sonuç:** Kişisel ekran için mobilde eşitlenen görevler ve kişisel onay kayıtları kullanılabilir. CRM’deki tüm saha işlerini kapsadığı varsayılamaz. İnceleme kaynak kod ve PDD’lerle sınırlıdır. Canlı veri doluluğu ve sayısal sonuçlar ölçülmedi.

## Mevcut kaynaklar

| Kaynak | Kapsam ve sınır |
|---|---|
| CRM `GET /api/raporlar/personel`, `/api/raporlar/secenekler` | `ReportData.staff` şirket yöneticisine organizasyon içi personel kırılımı verir. Görev **oluşturma** tarihine göre güncel durumu, gecikmeyi, zamanında tamamlama oranını ve ortalama dakikayı hesaplar. Sonuç dakikası yoksa başlangıç–bitiş farkını kullanır. |
| CRM `GET /api/gorevler`, `/api/bakimlar`, `/api/destek-talepleri` | Görev ataması, bakım teknisyeni ve destek talebi sorumlusu ayrı ilişkilerdir. `ReportData` içinde bakım ve destek filtreleri farklı kişilere bağlanabilir. |
| Mobil `GET /api/dashboard/summary`, `/api/dashboard/calendar-stats`, `/api/dashboard/calendar-items`, `/api/tasks/calendar` | `DashboardRepository` ve `CalendarStats` bugün, bu hafta, yaklaşan bakım ve gecikme için planlama verisi sunar. Geçmiş performans serisi sağlamaz. |
| Mobil `GET /api/tasks/history/statistics`, `/api/tasks/history`, `/api/tasks/{id}/approval-history` | `ApprovalHistoryRepository` tarih aralığını son etkinliğe uygular. Görev durum dağılımı alınabilir. Bir görevdeki bütün kararları veya dönemde biten işleri bu dağılımdan çıkarmak hatalı olur. |
| Mobil `GET /api/tasks/{id}/history?timeline=true` | Olay ayrıntısı için kullanılabilir. Grafik üretmek için görev başına istek gönderilmemeli. |

## Önerilen ölçüm sözlüğü

Her sorguda önce organizasyon, kişi ve erişilebilir atama belirlenir. Görev, gönderim ve olay grupları ayrı toplanır. Çoklu onay satırları görev sayısını veya süreyi çoğaltmamalıdır.

| Gösterge | Zaman alanı ve hesap |
|---|---|
| Tamamlanan görevler | `gorevler.bitis_tarihi` dönemde ve `crm_durumu=tamamlandi` olan tekil görevler. `kapatildi` ayrı gösterilir. İptaller başarıya eklenmez. |
| Bakım ve arıza görevleri | Aynı tamamlanan kümede `gorev_turu=bakim/ariza`. Bunlar toplamın alt kümeleridir. Benzersiz bakım veya çözülen talep sayısı için CRM’de ilgili kayıt kimliği, sonuç durumu, sorumlu ve bitiş tarihi gerekir. |
| Zamanında tamamlama | Bitişi son tarihe eşit veya erken olanlar / her iki tarihi bulunan tamamlananlar. Payda ve eksik tarih sayısını döndür. |
| Güncel iş yükü | Mevcut açık görevler, devam edenler, onay ve düzeltme bekleyenler. Son tarihi geçmiş açık görevler ayrıca işaretlenir. Geçmiş dönem sonu durumu gibi gösterilmez. |
| Toplam ve ortalama çalışma | Dönemde biten görevlerin doğrulanmış `birikmis_sure_ms` değerleri. Duraklamalar için `WorkflowRepository` sayaç mantığını koru. Varsayılan sıfırın gerçek ölçüm olduğu kanıtlanamıyorsa dışla. Ortalama paydası ölçülen görev sayısıdır. |
| Onay ve iade | `onay_islemleri.degerlendirme_tarihi` dönemde olan kişisel gönderimlerde son geçerli karar. `CRM_ONAY/YEREL_ONAY` ve `CRM_IADE/YEREL_IADE` ayrı sayılır. Onay oranı onay / (onay + iade). Bekleyenleri dışla. Aynı gönderimi yerel ve CRM aşamalarında iki kez sayma. |
| Revizyon | İade alan tekil görev sayısı ile `gorev_islem_gecmisi` içindeki kişisel `REVIZYON_BASLATILDI` olaylarını ayrı göster. Başlatma için `islem_tarihi` kullan. |
| Karar bekleme süresi | Karara bağlanan her sürümde `degerlendirme_tarihi - gonderilme_tarihi`. Eksik veya negatif farkları dışla. Yönetici bekleme süresini teknisyenin çalışma süresine ekleme. |

`CrmAssignmentRepository` görev satırındaki atamayı günceller. Önceki teknisyenin işini yeni kişiye yazmamak için atama kimliği, gönderen ve olay sahibi kontrol edilmelidir. Sahibi doğrulanamayan geçmişi kişi toplamından çıkar ve kapsam eksikliğini belirt. Görev ömrü boyunca biriken süreyi çalışılan takvim günlerine dağıtmak için güvenilir başlatma, duraklatma ve devam aralıkları gerekir. Günlük mesai, verimlilik puanı, ilk müdahalede çözüm ve teknisyen sıralaması ilk kapsam dışında tutulmalı.

## Filtreler ve sunum

- Önerilen mobil uç `GET /api/performance/me?period=day|week|month&date=YYYY-MM-DD`. Sunucu organizasyonun ZoneId değeriyle yerel gün, pazartesi başlayan hafta veya takvim ayını hesaplar. Başlangıç dahil, sonraki dönem başlangıcı hariç. Yaz saati geçişinde sabit 24 saat varsayma.
- Günlük grafikte saatlik, haftalık ve aylık grafikte günlük tamamlanma sayıları önerilir. Bugünü içeren dönemde gelecekteki dilimler boş kalır. Geçmiş seçiminde güncel iş yükü ayrı ve zaman damgalı sunulur.
- Yanıt dönem sınırlarını, saat dilimini, hesaplama zamanını, kaynak kapsamını, sayıları, oran paydalarını, süre örneklem sayısını ve grafik serisini içermeli. Sıfır paydada oran null olur. Veri yoksa boş durum, ölçüm eksikse “Ölçülemedi”, bağlantı hatasında yeniden deneme göster. Doğrulanmış boş zaman dilimlerinde sıfır kullanılabilir.
- CRM Web `ReportCharts.jsx` Canvas kullanıyor. Flutter’da özel grafik paketi görülmedi. Mevcut Material bileşenleri ve gerekirse `CustomPainter` ile çubuk grafik, okunabilir değer listesi ve Semantics yeterli. Renk tek anlam taşıyıcısı olmamalı.

## Katmanlar ve erişim

- Mobil backend’de mevcut Controller → Service → Repository akışıyla salt okunur toplu sorgu ve yanıt DTO’su önerilir. Flutter’da model, servis, repository, provider ve ekran ayrılır. Filtre değişince eski yanıtlar yok sayılır. Oturum değişince sonuçlar temizlenir.
- `FIELD_PERSONNEL` yalnız kendi kapsamını görür. TenantContext üzerinden kişi ve organizasyon alınır. İstemciden kişi veya organizasyon seçimi kabul edilmez. Her ilişki organizasyonla sınırlandırılır. Yanıt no-store olmalı. Açıklama, müşteri, fotoğraf ve form içeriği aktarılmaz.
- Mobil `COMPANY_ADMIN` geçmiş sorgusu kendi arıza ve kontrol görevleriyle sınırlı. CRM kimlik sağlayıcısı saha personeliyle sınırlı. Mobil ekip raporu için mevcut yetkiler genişletilmemeli. İlk aşamada yetkili şirket yöneticisi CRM Web raporunu kullanır. Mobil ekip görünümü ayrıca onaylanırsa ayrı sunucu yetkisi, organizasyon içi personel doğrulaması ve denetim gerekir.
- Kişisel ilk sürüm için CRM değişikliği, migration veya yeni bağımlılık öngörülmüyor. Tüm CRM kayıtlarıyla karşılaştırma istenirse önce dönem ve süre tanımları eşitlenmeli. Eksik atama geçmişi veya bakım/talep bağlantıları için servis sözleşmesi ayrıca değerlendirilmelidir.

## PDD-037 aşamaları

| PDD | Çıktı |
|---|---|
| 037.02 | Metrik tanımları, dönemler, atama sahipliği, veri doluluğu ve yönetici kapsamı kararı |
| 037.03 | Kişisel toplu sorgu, DTO, API ve sunucu yetkilendirmesi |
| 037.04 | Flutter veri katmanları, filtreler, ekran ve boş/hata durumları |
| 037.05 | Grafik, erişilebilir değer listesi ve aynı ölçütle filtrelenebilen detaylar |
| 037.06 | CRM ile mutabakat ve yalnız onaylanırsa yönetici görünümü |
| 037.07 | Organizasyon izolasyonu, yeniden atama, çoklu revizyon, mükerrer karar, dönem sınırı, sıfır payda, eksik süre ve widget kabul testleri |

Bu aşamalar öneridir. Kod, şema ve bağımlılıklar değiştirilmedi. Test veya build çalıştırılmadı.
