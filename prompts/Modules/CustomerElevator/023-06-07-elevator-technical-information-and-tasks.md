# PDD-023.6 ve PDD-023.7 – Asansör Teknik Bilgileri ve Planlanan Görevler

Yalnızca mevcut Müşteri ve Asansör Detayları ekranındaki aşağıdaki bölümleri işlevsel hale getir. Paylaşılan tasarımı koru.

## PDD-023.6 – Teknik Özellikler, Kontrol ve Bakım Bilgileri

Seçilen asansöre göre mevcut gerçek verileri göster:

- Asansör kimliği ve türü.
- Marka, model ve seri numarası.
- Kapasite, durak sayısı ve hız.
- Kurulum yılı.
- Son periyodik kontrol tarihi ve kontrol sonucu.
- Son tamamlanan bakım tarihi.
- Yaklaşan bakım tarihi.
- Mevcut teknik değerlendirme ve kullanım bilgileri.

Yalnızca mevcut veri modelinde bulunan bilgileri kullan. Eksik alanlarda “Bilgi bulunmuyor” göster.



Bakım sonucunu resmi periyodik kontrol sonucu olarak kullanma. Bilinmeyen teknik durumu güvenli veya kullanıma uygun olarak gösterme.

## PDD-023.7 – Aktif Görevler ve Yaklaşan Bakımlar

- Seçilen asansöre ait yetkili aktif görevleri listele.
- Yaklaşan, tamamlanmamış ve iptal edilmemiş planlı bakım görevlerini göster.
- Görev numarası, türü, durumu, önceliği ve planlanan tarihi göster.
- Görevleri planlanan tarihe göre sırala.
- Mevcut görev detayına yönlendirme mekanizmasını kullan.
- Asansör seçimi değiştiğinde ilgili bölümleri güncelle.
- Yükleme, hata ve boş liste durumlarını ayır.

Mevcut müşteri detay API'sini ve görev altyapısını yeniden kullan. Gerekirse yalnızca ilgili veri sözleşmesini veya sorguyu genişlet.



Backend seviyesindeki teknisyen ve organizasyon izolasyonunu koru.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili detay ekranı, provider, model ve zorunlu backend sorgularını incele.
- Önceki geliştirmeleri yeniden yazma.
- Gereksiz refactoring yapma.
- Sahte teknik veri oluşturma.
- Yeni tablo, migration veya bağımlılık ekleme.
- CRM entegrasyonu yapma.
- İşlem geçmişi, parça geçmişi ve rapor bölümlerini geliştirme.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/CustomerElevator/023-06-07-elevator-technical-information-and-tasks.md`



İki aşamayı da prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver. Veri sınırlılıklarını belirt ve dur. PDD-023.8 aşamasına geçme.
