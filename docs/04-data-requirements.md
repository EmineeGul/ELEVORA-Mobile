# Veri gereksinimleri

Kimlikler kalıcıdır. Yeni gereksinimler yeni kimlik alır ve mevcut kimlikler yeniden numaralandırılmaz. Kabul kriterleri [izlenebilirlik matrisinde](07-requirements-traceability.md) yer alır.

## Kimlik ve organizasyon

| Kimlik | Gereksinim |
| --- | --- |
| DR-001 | Hesap, rol ve organizasyon ilişkileri korunmalıdır. |

## Müşteri

| Kimlik | Gereksinim |
| --- | --- |
| DR-002 | Her müşteri ilgili şirkete ait olmalıdır. |

## Asansör

| Kimlik | Gereksinim |
| --- | --- |
| DR-003 | Her asansör ilgili müşteriye bağlı olmalıdır. |

## Bakım

| Kimlik | Gereksinim |
| --- | --- |
| DR-004 | Bakım kaydı müşteri, asansör ve teknisyenle ilişkilendirilmelidir. |
| DR-013 | Bakım kontrol listesi, işlem, sorun, teknisyen notu ve malzeme adı ile miktarı bakım kapsamında tutulabilmelidir. |
| DR-014 | Bakım fotoğrafı ilgili bakım kaydıyla ilişkilendirilmelidir. |

## Görev

| Kimlik | Gereksinim |
| --- | --- |
| DR-005 | Görev kendi şirketiyle ve atama yapıldığında atanmış kullanıcıyla ilişkilendirilmelidir. |
| DR-006 | Görev kontrol listesi maddeleri ilgili göreve bağlanmalıdır. |
| DR-007 | Görev dosyaları ilgili göreve bağlanmalıdır. |

## Arıza

| Kimlik | Gereksinim |
| --- | --- |
| DR-008 | Arıza fotoğrafları ilgili destek kaydına bağlanmalıdır. |

## Fotoğraf ve imza

| Kimlik | Gereksinim |
| --- | --- |
| DR-009 | İmza kaydı ilgili operasyona bağlanmalıdır. |

## İşlem geçmişi

| Kimlik | Gereksinim |
| --- | --- |
| DR-010 | İşlem geçmişinde işlemi yapan kullanıcı ve işlem zamanı tutulmalıdır. |

## Veri izolasyonu

| Kimlik | Gereksinim |
| --- | --- |
| DR-011 | Şirketler arasında geçersiz veri ilişkileri oluşturulmamalıdır. |

## CRM entegrasyonu

| Kimlik | Gereksinim |
| --- | --- |
| DR-012 | Web ve mobil aynı iş kaydı için çakışan kopyalar oluşturmamalıdır. |

## Mevcut CRM kaynak kodundaki ortak veri modeli adayları

| Alan | Tablo adları |
| --- | --- |
| Kimlik ve organizasyon | `organizasyonlar`, `kullanicilar`, `roller`, `kullanici_rolleri` |
| Müşteri ve asansör | `musteriler`, `asansorler`, `asansor_fotograflari` |
| Bakım | `bakimlar` |
| Arıza ve destek | `destek_talepleri`, `destek_islemleri`, `destek_fotograflari` |
| Görev | `gorevler`, `gorev_kontrolleri`, `gorev_islemleri`, `gorev_dosyalari` |

Bu 15 adayın akademik 15 tablo koşuluna sayılıp sayılamayacağı henüz kesinleşmemiştir. Çalışan veritabanı ile karşılaştırma entegrasyon aşamasına aittir.

## Sonraki tasarımda değerlendirilecek veri yapıları

Mobil oturum kayıtları, bakım fotoğrafları, müşteri imzaları, bakım onay geçmişi ve mobil bildirim kayıtları henüz oluşturulmamış veri modeli adaylarıdır.
