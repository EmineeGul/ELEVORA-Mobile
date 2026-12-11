# CRM veri eşlemesi

PDD-003 teknik incelemesi, CRM için PostgreSQL 17.9, `public`, 59 tablo, 6 view ve 161 indeks bildirir. Aşağıdaki eşleme tasarım girdisidir. HTTP sözleşmeleri, rol dönüşümleri, geçişler ve dosya uçları entegrasyon ortamında doğrulanacaktır. [PDD-002 CRM analizi](../08-crm-integration-analysis.md)

| CRM kaynağı | Mobil kullanım | Yetkili yazma |
| --- | --- | --- |
| organizasyonlar | organizasyonlar.crm_organizasyon_id ve durum | CRM |
| kullanicilar | kullanicilar.crm_kullanici_id ve hesap/erişim/sürüm izdüşümü | CRM, izinli bağımsız mobil profil alanları Mobile |
| roller, yetkiler, kullanici_rolleri, rol_yetkileri | CRM doğrulamasıyla mobil rol eşlemesi | CRM yetki kaynağı |
| company_web_sessions | Mobil oturum yaşam döngüsünden bağımsız web oturumu | CRM |
| musteriler, asansorler, asansor_fotograflari | Yetkili REST okuması, görevde müşteri/asansör BIGINT referansı | CRM |
| gorevler, gorev_numaralari | Yerel görev kimliği, CRM görev kimliği, numara, atama ve sürüm | CRM |
| gorev_kontrolleri | CRM maddesi varsa kontrol_listesi_maddeleri.crm_kontrol_id | CRM kaynak tanımı, mobil yanıt |
| gorev_islemleri | Doğrulanmış geçmişte crm_islem_referansi | CRM işlemi, mobil eklemeli tarihçe |
| gorev_dosyalari, destek_fotograflari | Saha fotoğrafında kaynak türü + crm_dosya_id | Mobile yükleme ve metadata, CRM kabulü |
| bakimlar | Görev ve formda crm_bakim_id, formda baz bakım sürümü | CRM plan ve kabul, Mobile taslak |
| destek_talepleri, destek_islemleri | Görev ve formda crm_destek_id, formda baz destek sürümü | CRM talep ve kabul, Mobile müdahale taslağı |
| CRM onay akışı | onay_islemleri ve görev geçmişi | CRM nihai karar |

Her dış kimlik yerel tenant üzerinden çözülen `crm_organizasyon_id` ile taşınır. Mobil yerel ID’leri CRM iş kimliği olarak gönderilmez. Görev sürümü, bakım sürümü ve destek sürümü birbirinin yerine kullanılmaz. Bakım ve destek durumu ile planlanan tarihler yetkili CRM okumasından gelir. Form sürümü yerel revizyon numarasıdır.

## CRM görev durumu ve mobil sunum

| CRM değeri | Mobil iş bilgisi | Yerel çalışma ilişkisi |
| --- | --- | --- |
| acik | Açık | Atama yoksa saha düzenleme yetkisi yoktur. |
| atandi | Atandı | Geçerli atama ve CRM kuralları taslak açma önkoşuludur. |
| devam_ediyor | Devam ediyor | Yerel çalışma devam edebilir, düzenleme yetkisi ayrıca doğrulanır. |
| sorun_devam_ediyor | Sorun devam ediyor | Yerel çözüm notu CRM durumunu değiştirmez. |
| onay_bekliyor | Onay bekliyor | CRM kabulü sonrasında gönderim CRM_BEKLIYOR olabilir. |
| duzeltme_bekliyor | Düzeltme bekliyor | CRM iadesi ve güncel atama ile yeni revizyon açılabilir. |
| tamamlandi | Tamamlandı | Görünürlük ve değişiklik izinleri CRM kurallarına bağlıdır. |
| kapatildi | Kapatıldı | Geçmiş korunur, olası işlem CRM kuralına bağlıdır. |
| iptal_edildi | İptal edildi | Düzenleme dondurulur, bekleyen komutlar yeniden doğrulanır. |

Görev öncelikleri `dusuk → Düşük`, `orta → Orta`, `yuksek → Yüksek`, `kritik → Kritik` olarak sunulur. Görev türleri `bakim`, `ariza`, `kontrol`, `montaj`, `muayene`, `ziyaret`, `malzeme`, `idari`, `diger` olarak korunur. Bu değerler geçiş yetkisi vermez.

| Kaynak | CRM değeri | Mobil gösterim ve etkisi |
| --- | --- | --- |
| Bakım | Planlandı | Planlandı, tarih ve atama CRM’den okunur. |
| Bakım | Devam Ediyor | Devam Ediyor, form durumu ayrı okunur. |
| Bakım | Tamamlandı | Tamamlandı, CRM doğrulaması esas alınır. |
| Bakım | İptal Edildi | İptal Edildi, bağlı komutlar tekrar değerlendirilir. |
| Bakım | Gecikti | Gecikti, mobil hatırlatma uygunluğu ayrıca kontrol edilir. |
| Destek | yeni | Yeni |
| Destek | acik | Açık |
| Destek | islemde | İşlemde |
| Destek | beklemede | Beklemede |
| Destek | cozuldu | Çözüldü |
| Destek | kapatildi | Kapatıldı |
| Destek | atandi | Atandı |
| Destek | mudahale | Müdahale |
| Destek | parca | Parça |
| Destek | onay | Onay |
| Destek | duzeltme | Düzeltme |
| Destek | tamamlandi | Tamamlandı |
| Destek | iptal | İptal, yerel gönderimler yeniden değerlendirilir. |
| Destek | cozulemedi | Çözülemedi |
| Destek | cozum_yok | Çözüm yok |

Destek öncelikleri `dusuk → Düşük`, `normal → Normal`, `yuksek → Yüksek`, `acil → Acil` olarak gösterilir. Destek durumları CRM iş bilgisidir. Yerel `COZULDU`, `COZULEMEDI`, `PARCA_BEKLIYOR` saha sonucu olarak kalır, benzer CRM değerlerine otomatik geçiş üretmez.

| Mobil alan | Değerler | CRM’ye etkisi |
| --- | --- | --- |
| gorevler.mobil_durumu | TASLAK, CALISILIYOR, GONDERIM_BEKLIYOR, DONDURULDU, DUZELTME_TASLAGI | Yerel çalışma ve düzenleme; CRM iş durumu ayrı güncellenir. |
| Form durumu | TASLAK, DONDURULDU | Revizyonun değiştirilebilirliği. |
| Onay durumu | YEREL_BEKLIYOR, CRM_BEKLIYOR, CRM_ONAY, CRM_IADE, GECERSIZ | CRM önekli durum doğrulanmış yanıt veya uzlaştırma gerektirir. |
| Kuyruk | BEKLIYOR, GONDERILIYOR, TEKRAR_BEKLIYOR, KABUL, BASARISIZ, CATISMA, IPTAL | Komut teslimatı. KABUL doğrulanan hedef işlemin sonucudur. |
| Medya | BEKLIYOR, GONDERILIYOR, KABUL, BASARISIZ, CATISMA, UYARLAMA_BEKLIYOR | Nesne aktarımı, ayrı CRM hedefi ve kabul kontrolü. UYARLAMA_BEKLIYOR sözleşmesi eksik ekler içindir. |

Tanımsız CRM durumunda yerel CRM izdüşümü geçersiz değerle değiştirilmez. Güvenli hata kaydı açılır ve güncel kayıt üzerindeki işlem engellenir. Geçiş matrisi CRM doğrulamasından sonra tamamlanır.

## Teslimat ve eşzamanlılık

1. Şirket, rol, atama, hedef ve beklenen CRM kaynak sürümü denetlenir. Yerel saha değişikliği, donmuş gönderim ve ilgili kuyruk kayıtları tek mobil transaction’da yazılır. Yalnız CRM’de oluşacak görevin ilk komutu görev bağı olmadan yazılır.
2. İşleyici hazır satırı kilitleyip kiralar, deneme sayısını artırır ve transaction’ı kapatır. HTTP çağrısı kilit dışındadır. Yanıt işlenirken kira kimliği karşılaştırılır. Süresi dolmuş işleyici daha yeni denemenin sonucunu ezemez. Aynı operasyonun bağımlı komutları önceki adım doğrulanana kadar alınmaz.
3. Aynı değişmez komut aynı UUID ile tekrar edilir. CRM, organizasyon ve komut kimliği kapsamında aynı istek gövdesini, sonucu ve eşzamanlı tekrarları atomik tekilleştirebilmelidir. Aynı anahtar farklı gövdeyle gönderilirse reddedilmelidir. Korelasyon kimliği birden fazla adımı bağlar. Beklenen sürüm güncellemenin hangi CRM kaydına ve sürümüne uygulanacağını belirler.
4. CRM’nin hedef, komut ve sonuç/sürüm bilgisi doğrulandığında yerel durum, geçmiş ve varsa dosya kimliği atomik işlenir. Belirsiz timeout veya başarısız yerel commit’te aynı komut kimliğiyle kabul sorgulanır. CRM idempotency ve sonuç sorgusu desteklenmiyorsa sonucu belirsiz yazma otomatik tekrarlanmaz. Fotoğraf komutları içerik yerine yerel nesne kimliği taşır ve hedefte tekilleştirme gerektirir.
5. CRM değişiklikleri pull veya event yoluyla alınabilir. İkisi için de tenant kapsamı, yetkili servis ve eski/tekrar olayları ele alan sürüm/olay kimliği gerekir. Sürüm sırası doğrulanamıyorsa güncel CRM kaydı okunur.

| Senaryo | Davranış |
| --- | --- |
| Atama değişti, görev iptal oldu veya hesap pasif | Saha erişimini kes, bekleyen komutu gönderim öncesinde yeniden yetkilendir, geçmişi koru. Önceden yola çıkan komut için CRM de yetki ve sürüm denetler. |
| Eşzamanlı güncelleme veya eski sürüm, HTTP 409 | CATISMA. CRM son durumu tenant kapsamında getir, yerel sürümü koru, kullanıcı uzlaştırır. Yeni içerik ve yeni baz sürümü için yeni komut kimliği oluştur. |
| Fotoğraf geçersiz veya yükleme başarısız | JPEG/PNG ve 5 MiB sınırını içerikten doğrula. Bağımlı gönderimi bloke et. Geçici hata ile kalıcı doğrulama hatasını ayır. |
| Tekrarlı istek, timeout veya CRM kesintisi | Aynı komutu sonuç sorgusu veya idempotent tekrar ile çöz. Gecikmeli tekrar, üst sınır ve belirsiz sonuç yönetimi API sözleşmesine bağlıdır. |
| Yönetici kararı değişti veya form döndü | CRM kararı tarihçeye eklenir. Düzeltme yeni revizyon üretir. Önceki gönderim, cevap görüntüsü ve imza sürümü korunur. |
| Görev onayı başarılı, bakım/destek güncellemesi başarısız | Alt iş kaydı ayrı kontrol edilir. Yalnız eksik adım retry/uzlaştırma görür. İlgili bütün adımlar doğrulanınca birleşik operasyon tamamlandı sayılır. |

## CRM’de gereken sözleşmeler

- Güvenli mobil giriş ve erişim doğrulaması, hesap/şirket etkinliği, rol ve atama, parola değişikliği, zorunlu parola yenileme ve oturum sürümü.
- Yetkili görev, müşteri, asansör, bakım ve destek okuması. Görev oluşturma, atama, başlatma, onaya gönderme ve karar işlemleri için doğrulanmış geçiş ve hata sözleşmesi.
- Kaynak başına sürüm önkoşulu, idempotent komut kabulü ve sonuç sorgusu. Web değişikliklerinin mobilde izlenmesi için güvenilir olay veya sorgu sözleşmesi.
- Görev, bakım ve destek sonucunun CRM tarafından koordine edilmesi. PDD-003 bulgusuna göre görev onayı, bağlı bakım veya destek kaydını kendiliğinden tamamlamaz. Atomik CRM işlemi veya bağımlı adımlı uzlaştırma sözleşmesi gereklidir.
- Fotoğraf bağlama, genel dosya kapsamı, bakım fotoğrafı ve teslim imzası için yetkili aktarım/okuma sözleşmeleri. İmza için CRM kabul yolu doğrulama bekler.
