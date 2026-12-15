# Testler ve manuel kabul

İzole PostgreSQL 17 üzerinde V1–V7 uygulandı. Yerel Flyway validate geçti. PDD-014 dahil ortak Maven test koşusunda 47 test geçti. Güncel verify ve Flutter toplamları [PDD-015 raporundadır](../015-validation.md).

| Test | Sonuç |
|---|---|
| MaterialQuantityTests | Ondalık üst sınır, sıfır, negatif ve bölünemez birim doğrulamaları geçti. |
| concurrentSerialInstallAndRetry | Aynı serinin iki farklı asansöre eşzamanlı yazımında 200 ve 409 alındı. Tek kullanım kaldı. Mantıksal silme sonrası yeniden kullanım ve geçmiş geçti. |
| materialStatusNeedsAndDecimals | Tekrarlanan istek, değiştirilen birim, kesirli miktar, Hayır çelişkisi ve ihtiyaç ayrımı geçti. |
| replacementPhotosAndVersionStayScoped | Başka görevin fotoğrafı, eksik veya çift seri, Diğer açıklaması, değişim nedeni, eski sürüm ve fotoğrafın korunması geçti. |
| Yönetici arıza ve servis senaryoları | Atanmış görevde kullanım seçimi, bakım kısıtı, başka personel ve organizasyon kontrolleri geçti. |
| material_management_test.dart | Birim toplamları, arama, tekrar anahtarı, dar ekranda seçim ve kayıt, seri ve gerekçe uyarısı geçti. |
| maintenance_screen_test.dart ve fault_service_screen_test.dart | Alt ekranlardan dönüşte girilen not ve başlangıç değeri korundu. |

## Manuel kabul

1. PDD-011-TEST veya PDD-012-TEST üzerinde not girin. Fotoğraf ve Belgeler üzerinden iki fotoğraf kaydedin.
2. Malzeme ve Parçalar içinde ölçü birimi metre olan kabloyu 1,125 ile ekleyin. Miktarı düzenleyin. Ayrı litre toplamını gözleyin.
3. Seri takipli röle seçin. İki adet için iki farklı seri, neden ve eski parça işlemi girin. İki görev fotoğrafını bağlayın.
4. İhtiyaç ekleyin. Toplamın değişmediğini kontrol edin. Kayıt varken Hayır seçimini deneyin.
5. Değişimi silin. Sadece bağlı kullanımın kaldırıldığını ve iki fotoğrafın korunduğunu doğrulayın. Yeniden girişte geçmiş kullanım ve aktif özetleri karşılaştırın.
6. Kaydet ve Göreve Dön ile önceki nota ve başlangıca bakın. PDD-012-SERVICE-TEST ve yöneticiye atanmış arıza/servis görevinde tekrarlayın.

Gerçek Android etkileşimi, klavye davranışı ve bütün cihaz boyutları doğrulanmadı. Kullanıcı kabulü bekliyor.
