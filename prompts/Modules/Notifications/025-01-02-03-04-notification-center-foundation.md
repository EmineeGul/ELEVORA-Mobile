# PDD-025.1–025.4 – Bildirim Merkezi Temel Geliştirmesi

ELEVORA Mobile projesinde paylaştığım Bildirimler ekranı tasarımını referans alarak aşağıdaki dört aşamayı sırasıyla gerçekleştir.



Mevcut bildirim altyapısı varsa yeniden kullan. Tamamlanmış işlevleri baştan geliştirme.

## PDD-025.1 – Temel Bildirim Ekranı ve Navigasyon

Mevcut bildirim ekranını geliştir; yoksa `notifications_screen.dart` oluştur.



Ekranda aşağıdaki bölümler bulunsun:

- Sabit üst uygulama çubuğu, geri dönüş oku ve ayarlar ikonu.
- Bildirim Merkezi başlığı ve açıklaması.
- Toplam Bildirim, Okunmamış, Acil Bildirim ve İşlem Gerektiren istatistik kartları.
- Acil bildirim uyarı alanı.
- Arama ve filtreleme alanı.
- Tümü, Okunmamış, Görevler, Acil, Bakımlar, Onaylar ve Duyurular sekmeleri.
- Tümünü Okundu İşaretle bağlantısı.
- Bugün, Dün ve Daha Önce bildirim grupları.
- Tekrar kullanılabilir bildirim kartları.
- Bildirim Tercihleri bağlantısı.
- Kurumsal bilgilendirme kartı.

Mevcut lacivert ve turkuaz kurumsal temayı koru.



Ana Sayfa ekranındaki bildirim zilini bu ekrana bağla. Beş sekmeli alt navigasyonu koru. Altıncı sekme ekleme. Kullanıcının geldiği ana sekmenin aktif durumunu koru.



Henüz geliştirilmeyen işlemleri açıklamalı olarak pasif bırak.

## PDD-025.2 – Backend Bildirim Listeleme Servisi

Mevcut `bildirimler` tablosunu, entity, repository ve service altyapısını yeniden kullan.



Mevcut bildirim listeleme endpointi varsa genişlet; yoksa `GET /api/notifications` oluştur.



Mevcut veri modelinin desteklediği aşağıdaki bilgileri döndür:

- Bildirim kimliği.
- Bildirim türü.
- Başlık ve açıklama.
- Öncelik.
- Oluşturulma tarihi.
- Okunma durumu ve okunma tarihi.
- İlgili görev kimliği.
- İlgili kayıt türü ve kimliği.
- İşlem gerektirme durumu.

Yalnızca doğrulanmış kullanıcının kendi organizasyonuna ve hesabına ait bildirimlerini döndür.



İlişkili görev ve müşteri bilgilerinde mevcut erişim yetkilerini koru.



Bildirimleri en yeniden en eskiye sırala. Mevcut sayfalama altyapısını kullan.



Eksik alanları uydurma. Yeni bildirim üretme mekanizması oluşturma.

## PDD-025.3 – Flutter Model, Provider ve API Entegrasyonu

- Mevcut bildirim modelini kullan veya gerekli modeli oluştur.
- Mevcut API, repository ve provider mimarisine uygun bağlantıyı gerçekleştir.
- Bildirim kartlarını gerçek backend verilerine bağla.
- Bildirim türüne göre uygun ikon, renk ve kategori etiketi göster.
- Okunmuş ve okunmamış bildirimleri görsel olarak ayır.
- Yükleme, hata, boş liste ve tekrar deneme durumlarını ekle.
- Aşağı çekerek yenileme özelliğini ekle.
- Sayfalama veya ihtiyaç oldukça yükleme mekanizmasını destekle.
- Gereksiz API çağrılarını ve eski oturuma ait yanıtların gösterilmesini engelle.

İşletim sistemi bildirim izni kapalı olsa bile uygulama içi bildirim geçmişi görüntülenebilsin.

## PDD-025.4 – Bildirim İstatistikleri ve Tarih Grupları

Dört istatistik kartını gerçek verilere bağla:

- Toplam Bildirim.
- Okunmamış.
- Acil Bildirim.
- İşlem Gerektiren.

İstatistikler yalnızca yüklenmiş sayfadaki bildirimleri değil, kullanıcının yetkili bildirimlerinin tamamını kapsasın.



Gerekirse mevcut API yanıtına özet istatistikleri ekle.



Bildirimleri organizasyonun saat dilimine göre Bugün, Dün ve Daha Önce gruplarına ayır.



Türkçe tarih ve saat gösterimini kullan.



Acil ve işlem gerektiren durumları yalnızca mevcut güvenilir kayıtlar üzerinden belirle. Bildirimin okunmuş olması ilgili görevin tamamlandığı anlamına gelmesin.



Hesaplanamayan değerleri sıfır olarak gösterme.

## Ortak kurallar

- Paylaşılan Stitch tasarımını koru.
- Tasarımdaki örnek bildirimleri gerçek veri olarak ekleme.
- Mevcut yönetici onayı ve zorunlu düzeltme bildirimi kurallarını koru.
- Bildirim tercihlerini değiştirme.
- Bildirim okunma durumuyla görev operasyonel durumunu birbirinden bağımsız tut.
- Başka kullanıcıların bildirimlerine erişilmesini engelle.
- Yeni bildirim gönderme veya yönetici paneli oluşturma.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, bildirim, navigasyon ve zorunlu backend dosyalarını incele.
- Önceki PDD belgelerini topluca okuma.
- Mevcut servisleri ve ortak widgetları yeniden kullan.
- Gereksiz refactoring yapma.
- Yeni tablo, migration veya bağımlılık ekleme. Zorunluysa gerekçesini bildir ve onay bekle.
- Firebase Cloud Messaging entegrasyonu yapma.
- CRM entegrasyonu yapma.
- Arama, gelişmiş filtreleme, okundu işaretleme ve arşivleme işlemlerini henüz geliştirme.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Notifications/025-01-02-03-04-notification-center-foundation.md`



Dört aşamayı ayrı ayrı prompt indeksine ekle.



Stitch promptunu ve tasarım görselini arşivleme. Bunlar daha sonra kullanıcı tarafından eklenecek.



En fazla 6 maddelik kısa sonuç raporu ver. Tamamlanan aşamaları, mevcut veri sınırlılıklarını ve varsa engelleri belirt.



PDD-025.5 aşamasına geçme.
