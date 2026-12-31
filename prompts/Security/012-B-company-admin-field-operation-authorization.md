# PDD-012-B – Şirket Yöneticisi Saha İşlemi Yetkilendirmesi

COMPANY_ADMIN rolünün yalnızca kendi organizasyonunda kendisine atanmış arıza ve servis görevlerinde saha işlemleri gerçekleştirebilmesini onaylıyorum.



Aşağıdaki kuralları uygula:

- Şirket yöneticisi kendisine atanmış arıza ve servis görevlerini başlatabilsin.
- Başlatılmış görevlerine devam edebilsin.
- Arıza ve servis formunu oluşturabilsin.
- Teknik müdahale ve kontrol sonuçlarını kaydedebilsin.
- Taslak kaydedebilsin.
- İşlem özeti hazırlığına geçebilsin.
- Saha personeline uygulanan teknik doğrulamalar ve güvenlik kuralları şirket yöneticisine de uygulansın.
- Şirket yöneticisi başka bir teknisyen adına saha müdahalesi kaydı oluşturamasın veya başka teknisyenin müdahale formunu bu yetki üzerinden değiştiremesin.
- Organizasyon izolasyonu kesinlikle korunsun.
- Yönetici rolü teknik güvenlik doğrulamalarını atlamak için kullanılamasın.
- Kendi hazırladığı raporu onaylama konusu ileride yönetici onay modülü geliştirilirken ayrıca değerlendirilsin.
- Mevcut yönetici görüntüleme yetkileri değiştirilmesin.
- FIELD_PERSONNEL rolünün mevcut davranışları korunsun.

Backend ve frontend yetkilendirmelerini tutarlı şekilde uygula.



Bakım İşlemi modülünde aynı yetkilendirme kuralının uygulanıp uygulanmadığını incele. Tutarsızlık varsa raporla; PDD-011 kapsamındaki yetkileri izinsiz değiştirme.

## Testler

En az aşağıdaki senaryoları doğrula:

1. Yönetici kendisine atanmış arıza görevinde işlem yapabilir.
2. Yönetici kendisine atanmış servis görevinde işlem yapabilir.
3. Yönetici başka teknisyenin müdahale formunu değiştiremez.
4. Yönetici başka organizasyonun görevine erişemez.
5. Yönetici güvenlik doğrulamalarını atlayamaz.
6. Yönetici düzenlemeye kapalı görevleri değiştiremez.
7. Saha personelinin mevcut yetkileri korunur.
8. Önceki modüllerin regresyon testleri başarılıdır.

## PDD arşivleme

Bu promptun tamamını değiştirmeden aşağıdaki dosyada arşivle:



`prompts/Security/012-B-company-admin-field-operation-authorization.md`



Prompt indeksini, yetkilendirme belgelerini, iş kurallarını, test sonuçlarını ve gereksinim izlenebilirlik matrisini güncelle.



PDD-012 ve PDD-012-A promptlarını değiştirme.

## Geliştirme kuralları

- CRM uygulamasına müdahale etme.
- Emülatörü otomatik başlatma.
- Emülatörde otomatik giriş veya kullanıcı etkileşimi gerçekleştirme.
- Backend ve Flutter testlerini çalıştır.
- Flutter analyze çalıştır.
- Kendi başlattığın geçici süreçleri işlem sonunda kapat.
- 8082 portunu kontrol et.
- Git commit veya push gerçekleştirme.

İşlem tamamlandığında yapılan değişiklikleri, test sonuçlarını ve kalan sınırlılıkları raporla.
