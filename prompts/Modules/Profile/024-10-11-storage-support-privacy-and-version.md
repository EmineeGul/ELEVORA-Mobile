# PDD-024.10 ve PDD-024.11 – Depolama, Destek ve Uygulama Bilgileri

Yalnızca mevcut Profil ve Ayarlar ekranındaki aşağıdaki bölümleri işlevsel hale getir. Stitch tasarımını koru.

## PDD-024.10 – Depolama ve Güvenli Önbellek Temizleme

- Uygulama önbelleği ve güvenli geçici dosyaların gerçek boyutlarını hesapla.
- Mevcut depolama altyapısını yeniden kullan.
- Bekleyen yükleme sayısı için güvenilir veri kaynağı yoksa “Bilgi bulunmuyor” göster.
- Önbelleği Temizle butonuna onay penceresi ekle.
- Yalnızca güvenle silinebileceği doğrulanmış geçici dosyaları temizle.
- Temizleme sonrasında depolama değerlerini güncelle.
- Yükleme, başarı ve hata durumlarını yönet.

Görev taslaklarını, fotoğrafları, belgeleri, müşteri imzalarını, servis raporlarını, bekleyen yüklemeleri, oturum bilgilerini ve kullanıcı tercihlerini silme.



Güvenli dosya ayrımı yapılamıyorsa temizleme işlemini açıklamayla pasif bırak. Uygulama dizinlerini topluca silme.

## PDD-024.11 – Yardım, Destek, Gizlilik ve Sürüm Bilgileri

Aşağıdaki mevcut ayar satırlarını desteklenen içeriklere bağla:

- Kullanım Kılavuzu.
- Sıkça Sorulan Sorular.
- Teknik Destek.
- Yöneticimle İletişime Geç.
- Sorun Bildir.
- KVKK Aydınlatma Metni.
- Gizlilik Politikası.
- Kullanım Koşulları.
- Veri Güvenliği Bilgilendirmesi.
- Açık Kaynak Lisansları.
- Uygulama Hakkında.

Mevcut doğrulanmış içerikleri kullan. İçerikleri modal veya mevcut görüntüleme bileşenleriyle göster.



Gerçek destek bilgileri bulunmuyorsa sahte telefon, e-posta veya bağlantı oluşturma.



Hazırlanmamış hukuki belgeleri onaylanmış gibi gösterme. Desteklenmeyen seçenekleri açıklamayla pasif bırak.



Flutter'ın mevcut lisans görüntüleme altyapısını kullan.



Uygulama sürümünü mevcut paket bilgisi veya platform altyapısından dinamik olarak al. Sabit örnek sürüm numarası kullanma.



Kurumsal güvenlik bilgilendirme kartını ve mevcut tasarımı koru.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, settings_screen.dart ve zorunlu depolama, destek ve platform dosyalarını incele.
- Mevcut bileşenleri yeniden kullan.
- Yeni bağımlılık, tablo veya migration ekleme. Zorunluysa gerekçesini bildir ve onay bekle.
- Gereksiz refactoring yapma.
- Yeni destek sistemi veya ayrı destek ekranı oluşturma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Profile/024-10-11-storage-support-privacy-and-version.md`



İki aşamayı ayrı ayrı prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver. Desteklenmeyen özellikleri ve veri sınırlılıklarını belirt ve dur. PDD-024.12 aşamasına geçme.
