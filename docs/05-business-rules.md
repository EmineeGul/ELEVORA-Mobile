# İş kuralları

Kimlikler kalıcıdır. Yeni gereksinimler yeni kimlik alır ve mevcut kimlikler yeniden numaralandırılmaz. Kabul kriterleri [izlenebilirlik matrisinde](07-requirements-traceability.md) yer alır.

## Yetkilendirme

| Kimlik | Gereksinim |
| --- | --- |
| BR-001 | Yönetici yalnızca kendi şirketinin verilerini yönetebilir. |
| BR-002 | Saha personeli yalnızca kendisine atanmış operasyonlara erişebilir ve görev atayamaz. |
| BR-003 | Kullanıcı rolü backend tarafından doğrulanmalıdır. |
| BR-004 | Şirket kimliği güvenilir oturum bilgisinden belirlenmelidir. |
| BR-005 | İstekteki şirket kimliği tek başına yetkilendirme amacıyla kullanılamaz. |

## Kimlik doğrulama

| Kimlik | Gereksinim |
| --- | --- |
| BR-006 | Pasif kullanıcı işlem yapamaz. |
| BR-007 | Mobil erişimi kapalı saha personeli mobil sisteme erişemez. |

## Görev

| Kimlik | Gereksinim |
| --- | --- |
| BR-008 | Durum değişiklikleri mevcut CRM görev akışına uymalıdır. |
| BR-009 | Zorunlu kontrol maddeleri tamamlanmadan görev onaya gönderilemez. |
| BR-010 | Saha personeli görevini yönetici adına onaylayamaz. |
| BR-011 | Düzeltmeye gönderilen işlem yetkili saha personelince yeniden düzenlenebilir. |

## İşlem geçmişi

| Kimlik | Gereksinim |
| --- | --- |
| BR-012 | Görev durum değişiklikleri geçmişe kaydedilmelidir. |

## Saha operasyonu

| Kimlik | Gereksinim |
| --- | --- |
| BR-013 | Tamamlanan ve kapatılan kayıtlar mevcut CRM kurallarına göre değiştirilebilir. |

## Fotoğraf ve imza

| Kimlik | Gereksinim |
| --- | --- |
| BR-014 | Fotoğraf ve imza ilişkili kayıt olmadan saklanamaz. |

## CRM entegrasyonu

| Kimlik | Gereksinim |
| --- | --- |
| BR-015 | Web ve mobil arasında veri tutarlılığı korunmalıdır. |
