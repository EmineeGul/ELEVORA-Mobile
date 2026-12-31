# PDD-024.1 – Temel Profil ve Ayarlar Ekranı

Paylaştığım Stitch tasarımını referans alarak ELEVORA Mobile Profil ve Ayarlar ana ekranını oluştur.



Mevcut bir ayarlar ekranı varsa onu kullan; yoksa settings_screen.dart oluştur.

## Ekran bölümleri

- Personel profil kartı ve profil avatarı.
- Çalışma Özetim: Tamamlanan, Bakım, Arıza/Servis.
- Şirket ve Personel Bilgileri.
- Hesap ve Güvenlik.
- Bildirim Tercihleri.
- Uygulama Tercihleri.
- Cihaz İzinleri.
- Bağlantı ve Veri Durumu.
- Depolama ve Veri Kullanımı.
- Yardım ve Destek.
- Gizlilik ve Yasal Bilgiler.
- Kurumsal güvenlik bilgilendirme kartı.
- Çıkış Yap butonu.
- Uygulama sürüm bilgisi.

## Tasarım ve navigasyon

- Paylaşılan Stitch görseline bağlı kal.
- Mevcut kurumsal lacivert ve turkuaz temayı koru.
- Mevcut üst uygulama çubuğunu ve beş sekmeli alt navigasyonu kullan.
- Ayarlar sekmesini bu ekrana bağla.
- Yalnızca Ayarlar sekmesi aktif görünsün.
- Ana içerik kaydırılabilir, üst ve alt navigasyon sabit olsun.
- İlgili kategorileri açılabilir ve kapanabilir kartlar halinde düzenle.
- Mevcut ortak widget bileşenlerini yeniden kullan.
- Oturum modelindeki mevcut gerçek profil bilgilerini kullan.
- Eksik verileri uydurma. Henüz uygulanmamış işlevleri açıklamayla pasif göster.
- Mevcut çalışan çıkış işlevini bozma.

Bu aşamada yalnızca ana ekranın arayüzünü ve navigasyonunu tamamla.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, mevcut ayarlar ekranı, navigasyon ve gerekli ortak widget dosyalarını incele.
- Backend, API ve veritabanı geliştirmesi yapma.
- Yeni bağımlılık ekleme.
- Şifre değiştirme, bildirim kaydetme ve cihaz izinleri gibi işlevleri henüz geliştirme.
- Gereksiz refactoring yapma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Profile/024-01-profile-settings-base-ui.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-024.2 aşamasına geçme.
