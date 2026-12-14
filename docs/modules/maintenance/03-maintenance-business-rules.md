# Bakım İşlemi iş kuralları

## Liste ve yetki

Göreve atanmış listeler şirket ve görev kapsamıyla yüklenir. Hiç madde yoksa ekran açılır, “Bu bakım görevine henüz kontrol listesi atanmamıştır.” uyarısı gösterilir, taslak kaydedilebilir ve işlem özeti engellenir. Teknisyen liste atayamaz veya şablon oluşturamaz. Şablon ataması şirket yöneticisine ait manuel bir işlemdir. Asansör türü, bakım türü ve şirket prosedürleriyle şablon yönetimi daha sonraki aşamaya aittir. Yerel örnek görev ayrı bir SQL betiğiyle hazırlanır.

Uygulanamaz izni madde bazında belirlenir ve varsayılanı false değeridir. İzin verilmeyen sonuç backend tarafından reddedilir. İzin verilmiş zorunlu maddede gerekçesiz taslak kaydedilebilir, gerekçe girilene kadar madde ilerlemeye sayılmaz ve özet doğrulamasını geçmez. Teknisyen izin alanını değiştiremez.

## Güvenlik değerlendirmesi

| Uygunsuzluk durumu | İzin verilen değerlendirme |
| --- | --- |
| Kritik ve giderilmemiş, geçici müdahale yapılmış veya giderilme açıklaması ve yeniden kontrol teyidi eksik | Kullanıma uygun değil |
| Seviyesinden bağımsız olarak giderilmemiş ve güvenli kullanımı engelliyor | Kullanıma uygun değil |
| Kritik olmayan, giderilmemiş ve güvenli kullanımı engellemediği açıkça belirtilmiş | Ek müdahale gerekli veya Kullanıma uygun değil |
| Kritik giderilmiş, müdahale açıklanmış, yeniden kontrol teyit edilmiş ve başka engel bulunmuyor | Uygun seçilebilir |
| Güvenli kullanıma etkisi belirsiz | Uygun veya Ek müdahale gerekli kesinleştirilemez |

Birden fazla bulguda en kısıtlayıcı kural geçerlidir. Teknisyen değerlendirmeyi kendisi seçer. Eksiksiz bir rapor giderilmemiş kritik bulgu ve Kullanıma uygun değil değerlendirmesiyle özet aşamasına hazır olabilir. Bu aşama, görev durumunu veya asansörün kullanım yetkisini değiştirmez. Değerlendirme saha bakım raporunun parçasıdır ve resmi muayene ile yasal uygunluk belgesi ayrı işlemlerdir.

Daha önce kaydedilmiş uygunsuzluk değiştirildiğinde önceki içerik eklemeli görev geçmişine yazılır. Kayıtlı ve açık uygunsuzluk için müdahale sonucu önce bir taslakta belgelenir. Açık kritik bulgunun seviyesini düşürme veya açık güvenlik engelini belgesiz kaldırma sunucuda reddedilir.

## Taslak

Başlangıç zamanı görev başlangıcından gelir. Aynı görevin geçerli formu yeniden kullanılır. Taslak sürümü, farklı bir oturumdan kaydedilmiş değişiklikleri korur. Bakım formunun CRM bakım kimliği boş kalabilir. Yerel kimlik formun birincil anahtarıdır. Görev tamamlanmaz veya yönetici onayına gönderilmez.

- [Onay metninin tamamı](../../prompts/011-A-maintenance-business-rule-decisions.md)
