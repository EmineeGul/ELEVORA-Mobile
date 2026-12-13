# PDD-010 — Görev yaşam döngüsü ve başlatma kuralları

## Kullanıcı kararları

- Yalnızca **Atanmış** durumundaki ve oturum sahibine atanmış görev başlatılabilir. Atanmış personeli olsa bile Açık durumdaki görev başlatılamaz.
- Teknisyenin devam eden başka bir görevi yeni bir görevi başlatmasını engellemez.

## Durum ve işlem

| Durum | Ana işlem |
| --- | --- |
| Atanmış, mobil taslak ve başlangıç zamanı boş | Görevi Başlat |
| Devam ediyor | Göreve Devam Et |
| Sorun devam ediyor | Müdahaleye Devam Et |
| Onay bekliyor | Gönderilen Raporu Görüntüle |
| Düzeltme bekliyor | Düzeltmeleri Yap |
| Tamamlandı | Tamamlanan İşlemi Görüntüle |
| Kapatıldı | İşlem Kayıtlarını Görüntüle |
| Açık, iptal veya başlatılamayan atanmış durum | Ana işlem yok |

Backend doğrulanmış şirket ve kişi kapsamındaki görev satırını `FOR UPDATE` ile kilitler. Atanmış taslağın başlangıç zamanı boşsa sunucu saatiyle zaman kaydedilir ve `mobil_durumu` alanı `CALISILIYOR` olur. `crm_durumu` CRM izdüşümü olarak korunur. Okuma sorguları mobil çalışmayı Devam Ediyor olarak sunar. Nihai CRM iş durumları, mobil çalışma sunumunun önüne geçer.

Güncelleme ve `GOREV_BASLATILDI` geçmişi aynı transaction içindedir. Geçmiş eklenemezse güncelleme geri alınır. Tekrar veya eşzamanlı ikinci istek mevcut durumu görür ve 409 döner. İlk zaman ve tek geçmiş kaydı korunur. Başlatma yeni bakım, arıza veya kontrol listesi kaydı oluşturmaz. Planlanan zamana bağlı ek bir başlatma kısıtı uygulanmaz.

Bağlantı kaybında Flutter başlatmayı tekrar göndermeden görevin güncel durumunu sorgular. Onay bekleyen görevler dahil PDD-009 gecikme kuralları ortak backend hesabıyla uygulanır.
