# PDD-029.1 – Mobil Ana Sayfa Görev Verilerinin Düzeltilmesi

Mobil proje: C:\Mobil\ELEVORA Mobile



Referans CRM: C:\crm Bitirme\CRM



**Sorun:** CRM Web üzerinden saha personeline görev atanabiliyor ve mobil uygulamada görev kabul edilebiliyor. Ancak mobil ana sayfadaki görev özetleri, yaklaşan görevler ve grafikler boş kalıyor.



**Tek görev:** Sorunun gerçek nedenini tespit et ve mevcut mobil dashboard ekranının CRM üzerinden aktarılan gerçek görev verileriyle doğru çalışmasını sağla.

## Gereksinimler

- Görevlerim ekranında görünen gerçek görevlerle dashboard sorgularını karşılaştır.
- Dashboard API, repository, provider ve ekran arasındaki veri akışını kontrol et.
- CRM üzerinden aktarılan görevlerin personel, organizasyon, görev durumu ve tarih eşleşmelerini doğrula.
- Görev kabulü öncesindeki ve sonrasındaki durumların dashboard filtreleriyle uyumunu kontrol et.
- Bugünkü görevler, yaklaşan görevler, bekleyen görevler, devam eden görevler, tamamlanan görevler ve mevcut grafiklerin gerçek verilerle hesaplanmasını sağla.
- Tarih filtrelerinde organizasyonun saat dilimini dikkate al.
- Görev atama, kabul etme, başlatma, duraklatma, devam etme ve tamamlama sonrasında ana sayfanın güncellenmesini sağla.
- Ana sayfaya geri dönüldüğünde güncel verilerin alınmasını sağla.
- Arka plan veri yenilemelerinde ekranın gereksiz yere sıfırlanmasını engelle.
- Grafiklerde sahte, sabit veya rastgele veri kullanma.
- Gerçek veri bulunmadığında doğru boş durum göster.
- API hatalarını gerçek veri yokmuş gibi gösterme.
- Personel ve organizasyon izolasyonunu koru.
- PDD-028 güvenli oturum yönetimini bozma.
- Mevcut Stitch tasarımını, renkleri, kartları ve navigasyonu değiştirme.
- Çalışan görev atama ve kabul mekanizmalarını bozma.
- CRM tarafını yalnızca sorunun kaynağı oradaysa değiştir.
- İkinci bir görev veya dashboard altyapısı oluşturma.

## Token tasarrufu kuralları

- Yalnızca dashboard ve ilgili görev sorgusu dosyalarını, geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Önceki PDD belgelerini topluca okuma.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Veritabanındaki mevcut kayıtları değiştirme.
- Commit veya push yapma.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver:

1. Sorunun gerçek nedeni.
2. Yapılan düzeltmeler.
3. Dashboard verilerinin güncellenme davranışı.
4. Değiştirilen dosyalar.
5. Bekleyen manuel doğrulamalar.

Görev tamamlandığında dur. Başka modüllere geçme.
