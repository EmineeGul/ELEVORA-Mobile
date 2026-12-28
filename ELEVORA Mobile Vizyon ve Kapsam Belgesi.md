**ELEVORA MOBILE**

**Vizyon ve Kapsam Belgesi**

Yazılım projesi \| Sürüm 1.1 \| 28 Aralık 2026

Belgenin amacı: Ürünün iş hedeflerini, fonksiyonel sınırlarını, paydaşlarını ve kabul yaklaşımını tanımlamak. Bu belge kapsam tanımıdır; tüm işlevlerin üretim ortamında doğrulandığına ilişkin bir test raporu değildir.

# 1. Vizyon ve iş ihtiyacı

Saha teknisyenlerinin bakım, arıza ve servis çalışmalarını kâğıt formlar veya dağınık iletişim kanallarıyla yürütmesi, kayıt kaybı ve gecikmeli raporlamaya yol açabilir. ELEVORA Mobile, teknik görevleri mobil cihaz üzerinden yönetilebilir, kanıtlanabilir ve izlenebilir hale getirmeyi hedefler. Vizyonu, sahadaki işlemler ile merkezi operasyon yönetimi arasındaki bilgi akışını güçlendirmektir.

# 2. Paydaşlar ve hedef kullanıcılar

Saha teknisyenleri: atanan görevleri görüntüler, yürütür ve raporlar. Operasyon yöneticileri: görev sonuçlarını değerlendirir ve onay süreçlerini takip eder. Müşteriler: teslim onayı ve imza sürecine katılır. Sistem yöneticileri: erişim, yapılandırma ve servis sürekliliğini yönetir.

# 3. Kapsam dahilindeki işlevler

- **Kimlik doğrulama:** Giriş, güvenli oturum ve şirket/atama bazlı erişim.

- **Ana sayfa ve görevler:** Görev özeti, öncelikler, arama, filtreleme, takvim ve görev detayları.

- **Bakım işlemleri:** Kontrol listeleri, uygunsuzluklar ve yapılan işlemlerin kaydı.

- **Arıza ve servis:** İlk inceleme, teşhis, müdahale, son kontrol ve takip bilgileri.

- **Saha kanıtları:** Fotoğraf, belge, kullanılan malzeme ve parça kayıtları.

- **Rapor ve teslim:** İşlem özeti, servis raporu, PDF çıktısı, müşteri imzası veya gerekçeli imzasız girişim.

- **Onay ve geçmiş:** Görevi tamamlama, yönetici değerlendirmesi, kişisel gönderimler ve sürümlü rapor geçmişi.

- **CRM bağlantısı:** Görev ve müşteri bağlamının alınması, saha sonuçlarının merkezi süreçlerle ilişkilendirilmesi.

# 4. Kapsam dışı işlevler

Şirket çapında satış, teklif, sözleşme, ödeme ve stok satın alma yönetimi; kapsamlı yönetici web paneli; müşteri kaybı tahmin modelinin eğitimi; fiziksel asansör kontrolü ve resmi güvenlik sertifikasyonu. iOS dağıtımı, tam çevrimdışı eşitleme ve otomatik rota optimizasyonu bu belgede teslim taahhüdü değildir.

# 5. Ürün sınırı ve entegrasyon

Mobil uygulama, kendi frontend ve backend bileşenleri bulunan ayrı bir üründür. CRM yönetim ve planlama tarafını, Mobile ise saha yürütme ve kanıt toplama tarafını temsil eder. Kullanıcının bildirdiği bağlantı kapsamında yetkili veri aktarımı öngörülür. Görev kimliği, şirket bağlamı, durum, rapor ve onay bilgilerinin tutarlılığı entegrasyon kabulünde kontrol edilmelidir.

# 6. Teknik yaklaşım ve kalite hedefleri

Flutter/Dart Android arayüzü; Java 17, Spring Boot ve Maven REST API; PostgreSQL 17 ve Flyway. Katmanlı mimari, JWT tabanlı oturum, şirket ve görev yetkilendirmesi, güvenli dosya erişimi, Türkçe arama desteği ve kullanıcı dostu saha arayüzü temel hedeflerdir. Rapor ve imza ilişkisi korunmalı, kayıtlar izlenebilir olmalıdır.

# 7. Başarı ve kabul ölçütleri

Teknisyen yalnızca yetkili görevlerini görüntüleyebilmeli; görevi başlatıp teknik formu doldurabilmeli, ek ve malzeme kaydedebilmeli, rapor ve teslim bilgilerini gönderebilmelidir. Eksik zorunlu bilgiler gönderimi engellemeli; yönetici değerlendirmesi ve rapor geçmişi izlenebilmelidir. CRM ile örnek görev ve sonuç aktarımı ayrıca doğrulanmalıdır.

# 8. Varsayımlar, bağımlılıklar ve riskler

Desteklenen Android cihaz, uygun kullanıcı hesabı, erişilebilir API ve gerekli cihaz izinleri varsayılır. Bağlantı kesintileri, büyük dosyalar, hatalı görev eşlemeleri ve eksik müşteri imzası operasyonu etkileyebilir. Tam çevrimdışı çalışma veya üretim ortamı kabulü ayrıca kanıtlanmadıkça tamamlanmış sayılmaz.


