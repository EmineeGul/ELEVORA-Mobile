# PDD-030.2-R01 – CRM Bakım Kontrol Listesi Aktarımı

Mobil proje: C:\Mobil\ELEVORA Mobile



CRM projesi: C:\crm Bitirme\CRM



**İşletme kararı: A seçeneği onaylandı.**



CRM yöneticisi bakım kontrol maddelerini manuel belirleyecek. Mevcut görevlere de güvenli şekilde sonradan kontrol maddesi ekleyebilecek.



**Tek görev:** Mevcut CRM kontrol maddelerinin mobil bakım görevlerine aktarılmasını sağla ve kontrol listesi eksikliği nedeniyle görevlerin tamamlanamaması sorununu gider.

## Gereksinimler

- CRM'deki mevcut manuel kontrol maddesi oluşturma altyapısını yeniden kullan.
- Yeni bakım görevi oluşturulurken en az bir geçerli kontrol maddesi bulunmasını hem frontend hem backend tarafında zorunlu tut.
- Arıza ve servis görevlerinin mevcut kurallarını değiştirme.
- CRM görev atama işleminde gerçek kontrol maddelerini, kimliklerini ve sıralarını mobil backend'e aktar.
- Mobilde mevcut kontrol listesi ve kontrol listesi maddeleri tablolarını kullan.
- Teknisyenin bakım ekranında CRM yöneticisinin belirlediği gerçek maddeleri göster.
- Mevcut 3 ve 4 numaralı bakım görevleri gibi kontrol listesi bulunmayan açık görevlere CRM üzerinden sonradan madde eklenebilmesini sağla.
- Sonradan eklenen maddeleri mevcut mobil göreve aktar. Görevin yeniden oluşturulmasını gerektirme.
- Tekrarlanan aktarımlarda mükerrer kontrol maddesi oluşturma.
- Başlatılmış görevlerde mevcut cevapları, fotoğrafları, taslakları ve işlem geçmişini koru.
- Cevaplanmış kontrol maddelerinin kontrolsüz değiştirilmesini veya silinmesini engelle.
- Tamamlanmış ve onaylanmış görevlerin kontrol listelerini değiştirme.
- Kontrol listesi cevaplarının mevcut 30 saniyelik otomatik taslak kaydıyla CRM'e aktarılmasını sağla.
- Rapor doğrulamasının gerçek kontrol maddeleri ve cevapları üzerinden çalışmasını sağla.
- Zorunlu teknik doğrulamaları devre dışı bırakma.
- Sahte veya varsayılan kontrol maddeleri üretme.
- Personel, organizasyon ve görev izolasyonunu koru.
- Mevcut ekran tasarımlarını ve güvenli oturum yönetimini bozma.
- Yeni kontrol listesi şablon yönetim modülü oluşturma.
- Fotoğraf ve belge aktarımına bu aşamada müdahale etme.

## Token tasarrufu kuralları

- Yalnızca ilgili CRM görev oluşturma, kontrol maddeleri, mobil görev aktarımı ve bakım kontrol listesi dosyalarını incele.
- Geçerli AGENTS.md talimatlarına uy.
- Tüm repoyu tarama.
- Gereksiz refactoring, tablo veya bağımlılık ekleme.
- Test, build veya analyze çalıştırma.
- Mevcut veritabanı kayıtlarına doğrudan müdahale etme.
- Commit veya push yapma.

Promptu PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver:

1. CRM kontrol maddesi oluşturma ve doğrulama davranışı.
2. Mobil kontrol listesi aktarımı.
3. Mevcut görevlerin düzeltilme yöntemi.
4. Değiştirilen dosyalar.
5. Bekleyen manuel doğrulamalar.

Görev tamamlandığında dur. Sonraki aşamaya geçme.
