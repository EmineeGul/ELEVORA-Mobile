# PDD-024.3 – Flutter Profil Entegrasyonu ve Çalışma İstatistikleri

Mevcut settings_screen.dart ekranını genişletilen GET /api/auth/me endpointine bağla.

## Yapılacak işlemler

- Mevcut kullanıcı modelini yeni profil alanlarına uyumlu hale getir.
- Mevcut auth, repository ve provider altyapısını yeniden kullan.
- Profil kartında gerçek ad soyad, şirket, rol ve hesap durumunu göster.
- Profil avatarının baş harflerini gerçek kullanıcı adından oluştur.
- Şirket ve Personel Bilgileri kartını gerçek verilere bağla.
- Tamamlanan, Bakım ve Arıza/Servis istatistiklerini backend yanıtından göster.
- Null değerleri “Bilgi bulunmuyor” veya çizgi ile göster. Bilinmeyen istatistikleri sıfır olarak gösterme.
- Yükleme, hata ve tekrar deneme durumlarını ekle.
- Aşağı çekerek yenileme özelliğini ekle.
- Gereksiz API çağrılarını ve eski oturuma ait verilerin gösterilmesini engelle.

Mevcut Stitch tasarımını, navigasyonu ve çalışan kimlik doğrulama işlevlerini koru.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, settings_screen.dart, mevcut kullanıcı modeli ve gerekli auth bağlantı dosyalarını incele.
- Backend ve veritabanını değiştirme.
- Gereksiz yeni provider veya repository oluşturma.
- Yeni bağımlılık ekleme.
- Şifre değiştirme ve diğer ayar işlevlerini henüz geliştirme.
- Gereksiz refactoring yapma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Profile/024-03-flutter-profile-integration.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-024.4 aşamasına geçme.
