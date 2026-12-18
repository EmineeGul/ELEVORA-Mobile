# PDD-017-R01 · Görevi Bitir

Önceki sürümde son gönderim yalnızca İşlem Özetine Geç ile açılan doğrulama penceresinde bulunuyordu. Eksik bilgiler bu yolu da kapatabiliyordu.

## Mobil işlem

Aktif bakım, arıza ve servis görevlerinin detayında Ara Ver ile Görevi Bitir yan yanadır. İşlem Formunu Aç düzenleme yolunu korur. Görevi Bitir formu açarak doğrulamayı doğrudan başlatır. Form içindeki sayaç kartında aynı işlem bulunur. Taslak değiştiyse önce kaydedilir. Eksik bilgi durumunda Forma Dön, hazır durumda Vazgeç ve Onaya Gönder sunulur. Vazgeç görev durumunu değiştirmez. Kaydedilmiş taslak korunur.

POST /api/tasks/{id}/pause yalnızca süreyi durdurur. Mevcut sunucu duraklatılmış görevde submit isteğine 409 döndürür. Bu nedenle Göreve Devam Et ile /resume çağrılmadan gönderim sunulmaz. Başarı yalnızca /submit yanıtında veya bağlantı hatasından sonra tekrar okunan kayıtta onay_bekliyor doğrulanınca gösterilir. [API sözleşmesi](06-api-contract.md)

## Yerel veri ve gelecekteki CRM aktarımı

Mobil geliştirme veritabanında V8 zaten başarılıydı. Kaynak, elevora_auth_test ve elevora_mobile_db için Flyway sağlama toplamı 1671369277. Salt okunur denetimde iki sayaç sütunu, iki doğrulanmış karar kısıtı ve üç beklenen örnek görev bulundu. Migration yeniden uygulanmadı. Önceki veri kopyasıyla karşılaştırma yapılmadı.

Gelecekteki web incelemesinde organizasyon ve onay kimliği birlikte kullanılabilir. onay_islemleri.gonderim_icerigi içindeki task, draft, categories ve varsa report gönderim anını gösterir. milliseconds aktif süredir. materials ve materialState parça ve malzeme bilgilerini, attachments ise ek kimliklerini ve üst verilerini içerir. İkili dosyalar bu JSON içinde değildir. Gelecekteki erişim organizasyon, yetki ve dosya saklama kurallarıyla ayrıca tasarlanmalıdır.

Gönderim zamanı gonderilme_tarihi, karar zamanı degerlendirme_tarihi alanındadır. Revizyonda ayrı gönderim kimliği oluşur. bildirimler yerel uygulama olaylarını kaydeder. Bu kayıtlar web aktarımının kanıtı değildir. CRM bağlantısı veya aktarımı yapılmaz.

## Manuel kabul

1. Her üç türde aktif görevde detay düğmelerini kontrol edin. Ara Ver sonrası süre sabit kalmalı. Göreve Devam Et aynı süreden ilerlemeli.
2. Görevi Bitir ile eksikleri görün. Forma Dön ile düzenleyin. Formdaki düğme üzerinden Vazgeç seçin. Sayaç ve taslak korunmalı.
3. Onaya Gönder ile gönderin. Yönetici Onayı Bekleniyor, duran toplam süre, kilitli form, liste ve günlük özeti kontrol edin.
4. Uygulamayı tekrar açın. Gönderilen görevde çalışma işlemleri görünmemeli. Diğer aktif görev ilerlemeli.
