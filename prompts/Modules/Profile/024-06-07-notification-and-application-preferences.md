# PDD-024.6 ve PDD-024.7 – Bildirim ve Uygulama Tercihleri

Yalnızca mevcut Profil ve Ayarlar ekranındaki bildirim ve uygulama tercihlerini işlevsel hale getir. Stitch tasarımını koru.

## PDD-024.6 – Bildirim Tercihleri

Mevcut bildirim_tercihleri tablosunu ve bildirim altyapısını yeniden kullan.



Aşağıdaki tercihleri mevcut sistem desteğine göre bağla:

- Yeni görev atamaları.
- Acil arıza bildirimleri.
- Bakım hatırlatmaları.
- Görev planı değişiklikleri.
- Yönetici onayları.
- Düzeltme talepleri.
- Bildirim sesi.
- Titreşim.

Mevcut API yeterli değilse yalnızca gerekli tercih okuma ve güncelleme endpointlerini oluştur.



Kullanıcı yalnızca kendi tercihlerini değiştirebilsin. Organizasyon izolasyonunu koru.



Kurumsal olarak zorunlu bildirimler varsa kapatılmasını backend seviyesinde engelle.



Desteklenen tercihler otomatik kaydedilsin. Başarısız işlemde Switch önceki değerine dönsün ve hata mesajı gösterilsin.



Uygulama içi bildirim tercihleri ile işletim sistemi bildirim izinlerini birbirinden ayır.



Henüz desteklenmeyen bildirim kategorilerini açıklamayla pasif bırak. Yeni bildirim motoru veya Bildirimler ekranı oluşturma.

## PDD-024.7 – Uygulama Tercihleri ve Yerel Kayıt

- Uygulama dilini Türkçe olarak göster.
- Mevcut Açık Tema görünümünü koru.
- Fotoğraf yükleme kalitesi için Veri Tasarrufu, Standart ve Yüksek Kalite seçeneklerini mevcut fotoğraf işleme altyapısı destekliyorsa etkinleştir.
- Yalnızca Wi-Fi üzerinden büyük dosya yükleme tercihini mevcut yükleme ve bağlantı altyapısı destekliyorsa etkinleştir.
- Desteklenen cihaz bazlı tercihleri mevcut yerel depolama altyapısıyla kalıcı olarak kaydet.
- Uygulama yeniden açıldığında kaydedilen tercihleri yükle.
- Wi-Fi tercihi görev kayıtlarını veya kritik bildirimleri engellemesin.
- Desteklenmeyen işlevleri çalışıyormuş gibi gösterme.
- Koyu tema veya yeni dil desteği geliştirme.

Ayar değişikliklerinde mevcut başarı ve hata mesajı bileşenlerini kullan. Genel Tüm Ayarları Kaydet butonu oluşturma.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, settings_screen.dart, bildirim tercihleri ve zorunlu yerel depolama dosyalarını incele.
- Mevcut servisleri ve bileşenleri yeniden kullan.
- Yeni tablo, migration veya bağımlılık ekleme. Zorunluysa gerekçesini bildir ve onay bekle.
- Gereksiz refactoring yapma.
- CRM entegrasyonu yapma.
- Cihaz izinleri ve bağlantı durumu bölümlerini henüz geliştirme.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Profile/024-06-07-notification-and-application-preferences.md`



İki aşamayı ayrı ayrı prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver. Desteklenmeyen özellikleri belirt ve dur. PDD-024.8 aşamasına geçme.
