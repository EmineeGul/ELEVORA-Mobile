# Arıza ve Servis İşlemi iş kuralları

- `ariza` teşhis veya teşhis yapılamama kaydı ister. `kontrol`, arıza bulunmadığında servis değerlendirmesi ister ve Servis kontrolü gerçekleştirildi sonucu kullanılabilir.
- Görevin başlangıç zamanı görev kaydından gelir. Form veya özet kaydı görev durumuna, önceliğine ve atamasına müdahale etmez.
- Atanmış liste yoksa taslak kaydedilebilir ve özet hazırlığı engellenir. Uygulanamaz, yalnızca izinli maddelerde mümkündür. Zorunlu maddelerde gerekçe gerekir.
- Gerçekleştirilemedi, zorunlu güvenlik kontrolleri dahil bütün maddelerde kullanılabilir. Gerekçesiz taslak beklemede kalır. Gerekçeli sonuç kayıt ilerlemesine girer, başarılı kontrol sayısına girmez ve kullanıma açma önerisini engeller. Takip nedeni, açıklaması, önceliği ve önerilen tarihi ile kısıtlayıcı öneri tamamlanınca özet doğrulanabilir.
- Sınıflandırılmamış madde güvenlik kontrolü değil olarak varsayılmaz. Kullanıma açma önerisi için sınıflandırmalar tamamlanır ve güvenlik kontrolleri başarılı olur. Teknisyen sınıflandırmayı değiştiremez. Yönetim ekranı sonraki aşamaya aittir.
- Açık kritik bulguda yalnızca kullanım dışı kalma önerilir. Giderilme açıklaması ve yeniden kontrol teyidi olmadan kritik bulgu giderilmiş sayılmaz. Diğer güvenlik engellerinde kullanım dışı kalma veya yetkili değerlendirmesi seçilebilir. İlk incelemede mahsur kalma durumu Var veya Henüz doğrulanmadı ise açma önerisi engellenir.
- Geçici müdahale, giderilemeyen arıza veya ileri inceleme takip bilgisi gerektirir. Rapor hazırlığı ayrı bir doğrulama sonucudur. Güvenli kullanım kararı veya resmi sertifika üretmez.
- Kontrol değişikliklerinin önceki değeri görev geçmişine eklenir. Eski taslak sürümü HTTP 409 ile reddedilir.

## Şirket yöneticisinin saha işlemi

Şirket yöneticisi kendi şirketinde kendisine atanmış arıza ve servis kontrolü görevlerini listeler, başlatır ve sürdürür. Teknik müdahale ve kontrol kaydı, taslak kaydı ve özet doğrulaması saha personeliyle aynı servis ve kuralları kullanır. Başka teknisyenin veya organizasyonun görevleri kapsam dışıdır. Mevcut görüntüleme uçları ve PDD-011 bakım yetkisi korunur. Kendi raporunu onaylama kararı sonraki aşamaya aittir.

[PDD-012-A](../../prompts/012-A-fault-service-business-rule-decisions.md) · [PDD-012-B](../../prompts/012-B-company-admin-field-operation-authorization.md)
