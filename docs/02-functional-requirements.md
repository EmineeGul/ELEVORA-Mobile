# Fonksiyonel gereksinimler

Kimlikler kalıcıdır. Yeni gereksinimler yeni kimlik alır ve mevcut kimlikler yeniden numaralandırılmaz. Kabul kriterleri [izlenebilirlik matrisinde](07-requirements-traceability.md) yer alır.

## Kimlik doğrulama

| Kimlik | Gereksinim |
| --- | --- |
| FR-001 | Yönetici mevcut şirket hesabıyla giriş yapabilmelidir. |
| FR-002 | Saha personeli tanımlanmış mobil hesabıyla giriş yapabilmelidir. |
| FR-003 | Mobil erişimi kapalı saha personeli giriş yapamamalıdır. |
| FR-004 | Pasif kullanıcılar ve pasif şirketler sisteme erişememelidir. |
| FR-005 | Kullanıcı rolüne uygun ana sayfaya yönlendirilmelidir. |
| FR-006 | Kullanıcı güvenli şekilde çıkış yapabilmelidir. |
| FR-007 | Geçersiz ve süresi dolmuş oturumlar güvenli biçimde yönetilmelidir. |

## Ana sayfa

| Kimlik | Gereksinim |
| --- | --- |
| FR-008 | Yönetici şirketinin görev, bakım, arıza ve onay bekleyen işlem özetlerini görebilmelidir. |
| FR-009 | Saha personeli kendi atamalarının özetini görebilmelidir. |
| FR-010 | Görev durumları ve öncelikleri görüntülenebilmelidir. |
| FR-011 | Ana sayfa gerçek backend verilerini kullanmalıdır. |

## Görev yönetimi

PDD-005, şirket admininin FR-013 kapsamında kendisine görev atayabilmesini ve kendi atamalarında FR-018–FR-022, FR-026, FR-033–FR-037, FR-043–FR-045 ve FR-051–FR-056 kapsamındaki saha işlemlerini yürütebilmesini tanımlar. FR-023 kapsamında kendi tamamladığı işi onaylama kararı açıktır. [PDD-005 gereksinim eşlemesi](modules/authentication/01-authentication-requirements.md)

| Kimlik | Gereksinim |
| --- | --- |
| FR-012 | Yönetici görev oluşturabilmelidir. |
| FR-013 | Yönetici görevi uygun personele atayabilmelidir. |
| FR-014 | Görev müşteri, asansör, bakım veya destek kaydıyla ilişkilendirilebilmelidir. |
| FR-015 | Saha personeli yalnızca kendisine atanan görevleri görebilmelidir. |
| FR-016 | Yetkili kullanıcı görev detayını görüntüleyebilmelidir. |
| FR-017 | Görevler durum, öncelik ve tarihe göre filtrelenebilmelidir. |
| FR-018 | Saha personeli kendi görevini başlatabilmelidir. |
| FR-019 | Görev kontrol listesi doldurulabilmelidir. |
| FR-020 | Yapılan işlemler ve saha notları kaydedilebilmelidir. |
| FR-021 | Göreve dosya ve fotoğraf eklenebilmelidir. |
| FR-022 | Görev yönetici onayına gönderilebilmelidir. |
| FR-023 | Yönetici bekleyen görevi onaylayabilmeli veya düzeltmeye gönderebilmelidir. |
| FR-024 | Görev işlem geçmişi görüntülenebilmelidir. |
| FR-025 | Mevcut görev durumları ve öncelik kümeleri korunmalıdır. |
| FR-026 | Saha personeli düzeltmeye dönen görevini düzenleyip yeniden gönderebilmelidir. |
| FR-027 | Saha personeli tamamladığı görevleri görüntüleyebilmelidir. |

## Bakım yönetimi

| Kimlik | Gereksinim |
| --- | --- |
| FR-028 | Yönetici şirketinin bakım kayıtlarını görüntüleyebilmelidir. |
| FR-029 | Saha personeli kendisine atanmış bakımları görüntüleyebilmelidir. |
| FR-030 | Bakıma bağlı müşteri ve asansör bilgileri görüntülenebilmelidir. |
| FR-031 | Bakımın planlanan tarihi ve durumu gösterilmeli, mevcut CRM durumları ve form yapısı dikkate alınmalıdır. |
| FR-032 | Bakım kontrol listesi doldurulabilmelidir. |
| FR-033 | Yapılan bakım işlemleri kaydedilebilmelidir. |
| FR-034 | Sorunlar ve teknisyen notları kaydedilebilmelidir. |
| FR-035 | Kullanılan malzemelerin adı ve miktarı kaydedilebilmelidir. |
| FR-036 | Bakıma fotoğraf eklenebilmelidir. |
| FR-037 | Bakım için müşteri imzası alınabilmelidir. |
| FR-038 | Bakım sonuçları web uygulamasına aktarılabilmelidir. |
| FR-039 | Yetkili kullanıcı bakım geçmişini görüntüleyebilmelidir. |

## Arıza ve destek

| Kimlik | Gereksinim |
| --- | --- |
| FR-040 | Yönetici şirketine ait arıza ve destek taleplerini görüntüleyebilmelidir. |
| FR-041 | Saha personeli kendisine atanmış arızaları görüntüleyebilmelidir. |
| FR-042 | Arıza detayları ve ilişkili asansör bilgileri görüntülenebilmelidir. |
| FR-043 | Saha personeli müdahalelerini kaydedebilmelidir. |
| FR-044 | Arıza öncesi ve sonrası fotoğraflar eklenebilmelidir. |
| FR-045 | Müdahale sonucu ve açıklamaları kaydedilebilmelidir. |
| FR-046 | CRM destek talebi iş akışı korunmalıdır. |

## Müşteri ve asansör

| Kimlik | Gereksinim |
| --- | --- |
| FR-047 | Yönetici şirketinin müşterilerini görüntüleyebilmelidir. |
| FR-048 | Yönetici müşteri detayından müşteriye bağlı asansörleri görüntüleyebilmelidir. |
| FR-049 | Yetkili kullanıcı asansör detayını ve mevcut fotoğrafları görebilmelidir. |
| FR-050 | Personel yalnızca atandığı işlemlerle ilişkili müşteri ve asansör bilgilerine erişebilmelidir. |

## Fotoğraf ve imza

| Kimlik | Gereksinim |
| --- | --- |
| FR-051 | Kullanıcı telefon kamerasıyla fotoğraf çekebilmelidir. |
| FR-052 | Kullanıcı galeriden fotoğraf seçebilmelidir. |
| FR-053 | Fotoğraf yüklemesinde dosya türü ve boyutu doğrulanmalıdır. |
| FR-054 | Fotoğraf ilgili operasyon kaydıyla ilişkilendirilmelidir. |
| FR-055 | Müşteri dokunmatik ekranda imza verebilmelidir. |
| FR-056 | İmza ilgili bakım veya operasyonla ilişkilendirilmelidir. |
| FR-057 | Fotoğraf ve imza yalnızca yetkili kullanıcılara sunulmalıdır. |

## Bildirimler

| Kimlik | Gereksinim |
| --- | --- |
| FR-058 | Saha personeli yeni görev ataması bildirimlerini görebilmelidir. |
| FR-059 | Saha personeli görev onayı ve düzeltme bildirimlerini görebilmelidir. |
| FR-060 | Yönetici onay bekleyen işlem bildirimlerini görebilmelidir. |

## Profil

| Kimlik | Gereksinim |
| --- | --- |
| FR-061 | Kullanıcı kendi profilini görüntüleyebilmelidir. |
| FR-062 | Kullanıcı izin verilen profil alanlarını güncelleyebilmelidir. |
| FR-063 | Kullanıcı parolasını güvenli biçimde değiştirebilmelidir. |

## Personel

| Kimlik | Gereksinim |
| --- | --- |
| FR-064 | Yönetici şirketindeki personeli görüntüleyebilmelidir. |
| FR-065 | Yönetici şirketindeki personelin saha işlemlerini takip edebilmelidir. |

## CRM davranışına ilişkin sınırlar

- Görev durumları `acik`, `atandi`, `devam_ediyor`, `onay_bekliyor`, `duzeltme_bekliyor`, `tamamlandi`, `sorun_devam_ediyor`, `kapatildi`, `iptal_edildi` değerleriyle sınırlıdır. Öncelikler `dusuk`, `orta`, `yuksek`, `kritik` değerleridir.
- Asansörlere müşteri ve saha operasyonu detaylarından erişilir. Asansörler için bağımsız ana menü modülü kapsam dışındadır.
- Müşteri imzasının kapsamı saha hizmetinin teslim veya işlem teyididir. Nitelikli elektronik imza ve hukuki geçerlilik garantisi kapsam dışındadır.
- Bakım onay akışı ve bildirim altyapısı için açık kararlar [CRM entegrasyon analizinde](08-crm-integration-analysis.md) yer alır.
