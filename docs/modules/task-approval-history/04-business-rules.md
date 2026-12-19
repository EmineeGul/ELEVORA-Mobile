# İş kuralları

| Kategori | Kaynak durum ve koşul |
| --- | --- |
| Onay bekliyor | onay_bekliyor |
| Düzeltme istendi | duzeltme_bekliyor |
| Revizyon devam ediyor | devam_ediyor, son kişisel karar YEREL_IADE ve karardan sonra kayıtlı REVIZYON_BASLATILDI olayı |
| Tamamlandı | tamamlandi veya kapatildi |
| İptal edildi | iptal_edildi |

Devam eden revizyon düzeltme sayısına girer. İlk çalışma ve henüz başlanmamış görevler geçmişte sayılmaz. Tümü iptalleri kapsar. Tamamlanan sayısı iptalleri kapsamaz. Yönetici onayı bilgisi ancak gönderimde doğrulanmış karar varsa verilir.

Kart, sekme ve filtre penceresi aynı durum değerini kullanır. Diğer filtreler bütün sayaçlara uygulanır. Son işlem zamanı kayıtlı olay, gönderim, karar, rapor, teknik form, malzeme, teslim, bitiş ve görev oluşturma zamanlarının en yenisidir. Özel aralık başlangıcı ve bitişi dahildir. Tarih sınırları şirket saat diliminde hesaplanır.

İmza, gerekçeli imzasız girişim, geçersiz kayıt ve bekleyen teslim birbirinden ayrılır. İmzasız gönderim yönetici tarafından onaylansa bile imza adımı onaylanmış gösterilmez. Bekleyen karar geçmişe tamamlanmış olay olarak eklenmez.
