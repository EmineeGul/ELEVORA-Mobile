# PDD-025.9–025.11 – Bildirim Detayları, Tercihler ve Arşivleme

Mevcut Bildirim Merkezi ekranında aşağıdaki üç aşamayı sırasıyla gerçekleştir. Paylaşılan Stitch tasarımını ve önceki geliştirmeleri koru.

## PDD-025.9 – Bildirim Detayları ve Yönlendirme

Bildirim kartına dokunulduğunda detay penceresi aç.



Mevcut gerçek verilerden aşağıdaki bilgileri göster:

- Bildirim başlığı ve tam açıklaması.
- Bildirim türü ve önceliği.
- Oluşturulma tarihi ve saati.
- Okunma durumu.
- İlgili görev ve müşteri bilgileri.
- İşlem gerektirme durumu.

Bildirim türüne göre mevcut ekranlara yönlendirme sağla:

- Görev bildirimleri → Görev Detayı.
- Bakım bildirimleri → İlgili bakım görevi.
- Arıza bildirimleri → İlgili arıza görevi.
- Yönetici onayları → İlgili görev veya servis raporu.
- Düzeltme talepleri → Düzeltme gerektiren görev.

Bildirim detayı açıldığında mevcut bireysel okundu işaretleme servisini kullan.



İlgili kaydın silinmiş, erişilemez veya yetkisiz olması durumunda açıklayıcı mesaj göster.



Mevcut navigasyon ve backend erişim kontrollerini yeniden kullan. Yeni görev veya rapor ekranı oluşturma.



Bildirim açılması ilgili görevin operasyonel durumunu değiştirmesin.

## PDD-025.10 – Bildirim Tercihleri ve Olay Altyapısı

PDD-024 kapsamında geliştirilen Bildirim Tercihleri altyapısını yeniden kullan.

- Bildirim Merkezi'ndeki ayarlar ikonunu mevcut Bildirim Tercihleri bölümüne bağla.
- Bildirim tercihleri bağlantısını doğrudan ilgili ayarlar bölümüne yönlendir.
- Yönetici onayı bildirimlerinde mevcut kullanıcı tercihini koru.
- Düzeltme taleplerinin backend seviyesinde zorunlu kalmasını sağla.
- Mevcut bildirim üretim noktalarının Bildirim Merkezi ile uyumlu olmasını sağla.
- Bildirim tercihleri değiştiğinde geçmiş bildirimleri silme veya gizleme.
- Bildirim Merkezi'ne geri dönüldüğünde gerekli verileri yenile.
- İşletim sistemi bildirim izinleri ile uygulama içi bildirim tercihlerini ayrı tut.

Mevcut olay altyapısının desteklemediği görev atama, bakım hatırlatma, acil arıza ve plan değişikliği bildirimlerini çalışıyormuş gibi gösterme.



Yeni bildirim motoru, zamanlayıcı veya push bildirim sistemi oluşturma.

## PDD-025.11 – Arşivleme ve Son Arayüz Düzenlemeleri

Mevcut bildirim veri modelinde arşivleme desteği bulunup bulunmadığını yalnızca ilgili entity ve repository üzerinden kontrol et.



Arşivleme desteği varsa:

- Bildirimi Arşivle işlemini etkinleştir.
- Arşivlenen bildirimleri görüntüleme ve arşivden çıkarma işlevini ekle.
- Kullanıcı ve organizasyon izolasyonunu koru.
- Arşivlenen bildirimleri aktif liste ve sayaçlardan tutarlı şekilde ayır.
- Bildirimleri fiziksel olarak silme.

Arşivleme desteği yoksa yeni migration oluşturma. İlgili seçeneği açıklamayla pasif bırak ve sınırlılığı raporla.



Son arayüz düzenlemeleri:

- Bildirim kartlarının renk, ikon ve boşluk uyumunu koru.
- Uzun başlık ve açıklamalarda taşmayı engelle.
- Filtre, tarih grupları ve istatistik kartlarının görsel tutarlılığını sağla.
- Yükleme, hata, boş liste ve yetkisiz erişim durumlarını koru.
- Kurumsal bilgilendirme kartını düzenle.
- Beş sekmeli navigasyonu koru.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, bildirim ekranı, provider, repository, navigasyon, bildirim tercihleri ve zorunlu backend dosyalarını incele.
- Önceki PDD belgelerini topluca okuma.
- Mevcut servisleri ve widgetları yeniden kullan.
- Gereksiz refactoring yapma.
- Yeni tablo, migration veya bağımlılık ekleme.
- Sahte bildirim veya örnek veri oluşturma.
- CRM ve Firebase entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Notifications/025-09-10-11-notification-details-preferences-and-archive.md`



Üç aşamayı ayrı ayrı prompt indeksine ekle. Stitch promptunu ve görselini arşivleme.



En fazla 6 maddelik kısa sonuç raporu ver. Tamamlanan işlevleri, desteklenmeyen özellikleri ve veri sınırlılıklarını belirt.



PDD-025.12 aşamasına geçme.
