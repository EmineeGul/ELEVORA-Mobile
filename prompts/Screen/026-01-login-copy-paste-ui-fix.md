# PDD-026.1 – Giriş Ekranı Kopyala-Yapıştır Sorununun Giderilmesi

ELEVORA Mobile giriş ekranında e-posta ve şifre alanlarına kopyala-yapıştır işlemi yapıldığında istenmeyen yuvarlak görsel öğeler ortaya çıkıyor.



Yalnızca bu sorunu incele ve gider.

## Yapılacak işlemler

- Giriş ekranındaki e-posta ve şifre TextField/TextFormField bileşenlerini incele.
- Metin seçim tutamaçlarını, imleç davranışını, contextMenuBuilder, TextSelectionTheme ve focus yönetimini kontrol et.
- İstenmeyen yuvarlakların kaynağını belirle.
- Kopyala-yapıştır sonrasında gereksiz görsel öğelerin ekranda kalmasını engelle.
- E-posta ve şifre alanlarında normal kopyala-yapıştır işleminin çalışmasını koru.
- E-posta alanında metin normal, şifre alanında gizli gösterilmeye devam etsin.
- Şifre göster/gizle butonunun mevcut davranışını koru.
- Android klavyesinin ve standart metin seçim menüsünün çalışmasını bozma.
- Sorunu minimum kod değişikliğiyle gider.

## Kapsam ve token sınırı

- Yalnızca ilgili AGENTS.md, giriş ekranı, ortak giriş alanı widgetı ve gerekirse ilgili tema dosyasını incele.
- Bütün projeyi tarama.
- Mevcut Stitch tasarımını değiştirme.
- Kopyala-yapıştır özelliğini devre dışı bırakma.
- Şifre güvenliğini zayıflatma.
- Backend, API ve veritabanını değiştirme.
- Yeni bağımlılık ekleme.
- Gereksiz refactoring yapma.
- Test, analyze, build veya emülatör çalıştırma.
- CRM entegrasyonu yapma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Screen/026-01-login-copy-paste-ui-fix.md`



Prompt indeksini güncelle.



En fazla 5 maddelik kısa sonuç raporu ver. Sorunun kök nedenini, yapılan düzeltmeyi ve değiştirilen dosyaları belirt. Kesin neden doğrulanamıyorsa bunu açıkça bildir.



Başka bir geliştirmeye geçme.
