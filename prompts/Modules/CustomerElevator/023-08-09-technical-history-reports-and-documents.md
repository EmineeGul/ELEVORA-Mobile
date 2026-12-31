# PDD-023.8 ve PDD-023.9 – Teknik Geçmiş, Raporlar ve Belgeler

Yalnızca mevcut Müşteri ve Asansör Detayları ekranındaki aşağıdaki bölümleri işlevsel hale getir. Paylaşılan tasarımı koru.

## PDD-023.8 – Teknik İşlem ve Parça Geçmişi

Seçilen asansöre ait yetkili gerçek kayıtlardan:

- Tamamlanan bakım, arıza ve servis işlemlerini listele.
- İşlem tarihi, görev numarası, işlem türü ve teknik sonucu göster.
- Değiştirilen parçaları, miktarlarını, değişim tarihlerini ve mevcut seri numaralarını göster.
- Kullanılan malzeme ile değiştirilen parçayı birbirine karıştırma.
- Geçmişi yeniden eskiye sırala.
- İlgili görev detayına geçiş sağla.

## PDD-023.9 – Servis Raporları, Belgeler ve Fotoğraflar

- Seçilen asansöre ait erişilebilir servis raporlarını listele.
- Rapor numarası, tarihi ve onay durumunu göster.
- Mevcut rapor görüntüleme ve PDF indirme altyapısını kullan.
- Yetkili teknik belgeleri ve saha fotoğraflarını listele.
- Mevcut belge ve fotoğraf görüntüleme bileşenlerini kullan.
- Saha fotoğraflarını doğrulanmış asansör kimlik fotoğrafı olarak gösterme.
- Dosya erişiminde mevcut yetkilendirme ve güvenlik kurallarını koru.

## Ortak kurallar

Asansör seçimi değiştiğinde ilgili bölümler güncellensin. Yükleme, hata ve boş liste durumlarını ayır.



Mevcut müşteri detay API'sini ve önceki modülleri yeniden kullan. Gerekirse yalnızca ilgili sorguları genişlet.



Teknisyen ve organizasyon izolasyonunu backend seviyesinde koru. Ekran salt okunur kalsın.



Eksik kayıtları uydurma. Taslak raporları onaylanmış rapor olarak gösterme.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili detay ekranı, provider, model ve zorunlu backend dosyalarını incele.
- Önceki modülleri yeniden geliştirme.
- Önceki PDD belgelerini topluca okuma.
- Gereksiz refactoring yapma.
- Yeni tablo, migration veya bağımlılık oluşturma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/CustomerElevator/023-08-09-technical-history-reports-and-documents.md`



İki aşamayı da prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver. Varsa veri sınırlılıklarını belirt ve dur. PDD-023.10 aşamasına geçme.
