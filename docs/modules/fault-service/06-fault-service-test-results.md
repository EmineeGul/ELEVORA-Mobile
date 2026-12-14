# Arıza ve Servis İşlemi doğrulaması

| Kontrol | Sonuç |
| --- | --- |
| İzole PostgreSQL ve Maven | 35 test geçti. V1–V5 uygulandı. |
| Flutter birim ve widget | 48 test geçti. |
| Flutter analyze | Sorun bulunmadı. |
| Yerel Flyway | V5 başarılı. |
| Yerel örnek görevler | PDD-012-TEST ve PDD-012-SERVICE-TEST, her biri iki kontrol maddesiyle eklendi. Betik ikinci çalıştırmada aynı kayıtları kullandı. |
| Cihaz kabulü | Manuel doğrulama bekliyor. |

Backend testleri yetkili form açma, tekrar açma, görev türü, sürüm, kaynak başlangıç, CRM kimliği olmayan görev ve form, güvenlik sınıflandırması, gerekçeli Gerçekleştirilemedi, arızasız servis ve yetki kapsamını doğruladı. Flutter testleri arızasız servis görünümünü, gerekçe, güvenli kullanım ve kayıt çakışmasını kapsadı. Bakım, giriş, görev ve ana sayfa regresyonları çalıştırıldı.

## PDD-012-B regresyonu

| Doğrulama | Sonuç |
| --- | --- |
| Maven verify ve izole PostgreSQL | 37 test geçti, hata ve atlama yok. |
| Flutter unit ve widget | 50 test geçti. |
| Flutter analyze | Sorun bulunmadı. |

Backend testleri yöneticiye atanmış arıza ve servis görevlerinde listeleme, başlatma, devam durumu, taslak ve rapor hazırlığını doğruladı. Aynı şirketin başka teknisyenine ait ve başka şirkete ait formlar reddedildi. Güvensiz açma önerisi, düzenlemeye kapalı görev ve bakım erişimi engellendi. Saha personelinin önceki uçlarının testleri geçti. Widget testleri yönetici oturumundan iki görev türünü başlatma ve aynı göreve devam etmeyi doğruladı.

## Manuel doğrulama

1. Yerel backend'i 8082'de başlatın ve mevcut saha personeli hesabıyla oturum açın.
2. PDD-012-TEST'i başlatın. İlk inceleme, teşhis yapılamama açıklaması, müdahale ve sonucu kaydedin.
3. Zorunlu güvenlik maddesinde Gerçekleştirilemedi seçin. Gerekçe olmadan özetin hazır olmadığını ve kullanıma açma önerisinin engellendiğini görün. Gerekçe ve takip ile yeniden doğrulayın.
4. PDD-012-SERVICE-TEST'i açın. Arıza bulunmadığında servis değerlendirmesinin ve servis sonucunun kullanılabildiğini doğrulayın.
5. Taslağı yeniden açın. Kaydedilen alanları, geçen süreyi, sabit Görevler sekmesini, küçük ekranda klavyeyi ve geri dönüş seçeneklerini kontrol edin.
6. PDD-011-TEST'te bakım ekranının başlatma, süre ve kart görünümünü kontrol edin.
