# Fonksiyonel olmayan gereksinimler

Kimlikler kalıcıdır. Yeni gereksinimler yeni kimlik alır ve mevcut kimlikler yeniden numaralandırılmaz. Kabul kriterleri [izlenebilirlik matrisinde](07-requirements-traceability.md) yer alır.

## Mimari

| Kimlik | Gereksinim |
| --- | --- |
| NFR-001 | Flutter ve Spring Boot katmanları PDD-001 mimarisine uymalıdır. |
| NFR-004 | Frontend PostgreSQL'e doğrudan bağlanmamalıdır. |
| NFR-005 | Veri iletişimi REST API üzerinden yapılmalıdır. |

## Platform

| Kimlik | Gereksinim |
| --- | --- |
| NFR-002 | Mobil uygulama Android cihazlarda çalışmalıdır. |

## Arayüz

| Kimlik | Gereksinim |
| --- | --- |
| NFR-003 | Arayüz farklı mobil ekran boyutlarına uyum sağlamalıdır. |
| NFR-013 | Ağ hataları anlaşılır mesajlarla gösterilmelidir. |
| NFR-014 | Veri yüklenirken yükleme durumu gösterilmelidir. |
| NFR-015 | Boş sonuç durumları uygun biçimde gösterilmelidir. |
| NFR-016 | Başarısız işlem başarılı olarak gösterilmemelidir. |

## İletişim güvenliği

| Kimlik | Gereksinim |
| --- | --- |
| NFR-006 | Üretim iletişimi HTTPS üzerinden yapılmalıdır. |

## Kimlik güvenliği

| Kimlik | Gereksinim |
| --- | --- |
| NFR-007 | Kullanıcı parolaları açık metin olarak saklanmamalıdır. |

## Oturum güvenliği

| Kimlik | Gereksinim |
| --- | --- |
| NFR-008 | Mobil oturum bilgileri güvenli cihaz depolamasında tutulmalıdır. |

## Yetkilendirme

| Kimlik | Gereksinim |
| --- | --- |
| NFR-009 | Kimlik doğrulama ve yetkilendirme backend tarafından yapılmalıdır. |
| NFR-011 | Kullanıcıya yalnızca yetkili olduğu kayıtlar sunulmalıdır. |

## Veri izolasyonu

| Kimlik | Gereksinim |
| --- | --- |
| NFR-010 | Şirketler arasında veri izolasyonu sağlanmalıdır. |

## Doğrulama

| Kimlik | Gereksinim |
| --- | --- |
| NFR-012 | Hatalı ve eksik girişler frontend ve backend tarafından doğrulanmalıdır. |

## Veri tutarlılığı

| Kimlik | Gereksinim |
| --- | --- |
| NFR-017 | Eşzamanlı güncellemelerde mevcut sürüm kontrol mekanizmaları dikkate alınmalıdır. |

## Günlükleme

| Kimlik | Gereksinim |
| --- | --- |
| NFR-018 | Hassas bilgiler uygulama loglarına yazılmamalıdır. |

## Kişisel veriler

| Kimlik | Gereksinim |
| --- | --- |
| NFR-019 | Fotoğraf, imza ve kişisel verilerin işlenmesinde KVKK gereksinimleri dikkate alınmalıdır. |

## Test edilebilirlik

| Kimlik | Gereksinim |
| --- | --- |
| NFR-020 | Geliştirilen işlevler test edilebilir olmalıdır. |

## Dokümantasyon

| Kimlik | Gereksinim |
| --- | --- |
| NFR-021 | PDD promptları özgün halleriyle saklanmalıdır. |

Performans hedefleri ve ölçüm koşulları sonraki aşamada belirlenecektir.
