# PDD-024.8 ve PDD-024.9 – Cihaz İzinleri ve Bağlantı Durumu

Yalnızca mevcut Profil ve Ayarlar ekranındaki Cihaz İzinleri ve Bağlantı ve Veri Durumu bölümlerini işlevsel hale getir. Stitch tasarımını koru.

## PDD-024.8 – Cihaz İzinleri

Mevcut Flutter ve Android izin altyapısını yeniden kullan.

- Kamera izin durumunu göster.
- Fotoğraf ve dosya erişim durumunu göster.
- Konum izin durumunu göster.
- İşletim sistemi bildirim izin durumunu göster.
- İzin verildi, izin verilmedi, kullanım sırasında, gerekmiyor ve bilinmiyor durumlarını gerçek işletim sistemi verilerine göre ayır.
- Cihaz İzinlerini Yönet butonunu işletim sisteminin uygulama ayarlarına bağla.
- Kullanıcı uygulamaya geri döndüğünde izin durumlarını yenile.
- Ekran açılırken otomatik izin isteme.
- Desteklenmeyen izin sorgularını açıklamayla göster.

Gereksiz yeni cihaz izinleri ekleme. İşletim sistemi izinleri için sahte Switch oluşturma.

## PDD-024.9 – Bağlantı ve Veri Durumu

- İnternet bağlantısı ve backend erişilebilirliğini ayrı değerlendir.
- Mevcut bağlantı ve API altyapısını yeniden kullan.
- Sunucu bağlantısını mevcut güvenli endpoint üzerinden doğrula.
- Yetkilendirme hatasını bağlantı kesintisi olarak gösterme.
- Son başarılı veri güncelleme tarihini gerçek kayıtlardan göster.
- Bekleyen yükleme sayısını yalnızca mevcut güvenilir veri kaynağı varsa göster.
- Bağlantıyı Kontrol Et butonunu işlevsel hale getir.
- Kontrol sırasında yükleme göstergesi kullan.
- Zaman aşımı ve bağlantı hatalarını yönet.
- Tekrarlanan gereksiz API çağrılarını engelle.

Bilinmeyen değerleri sıfır veya başarılı durum olarak gösterme.



CRM senkronizasyonu, otomatik yedekleme veya çevrimdışı çalışma desteği ekleme.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, settings_screen.dart ve zorunlu izin, platform ve bağlantı dosyalarını incele.
- Mevcut servisleri yeniden kullan.
- Yeni bağımlılık, tablo veya migration ekleme. Zorunluysa gerekçesini bildir ve onay bekle.
- Gereksiz refactoring yapma.
- CRM entegrasyonu yapma.
- Depolama ve önbellek temizleme bölümünü henüz geliştirme.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Profile/024-08-09-device-permissions-and-connectivity.md`



İki aşamayı ayrı ayrı prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver. Desteklenmeyen özellikleri ve veri sınırlılıklarını belirt ve dur. PDD-024.10 aşamasına geçme.
