CRM: `C:\crm Bitirme\CRM`\
Mobil: `C:\MOBİL\ELEVORA Mobile`



Saha personeli “Görevi Bitir” veya “Göreve Devam Et” butonuna bastığında Bakım İşlemi ekranında “Bu işlem için erişim yetkiniz bulunmamaktadır” hatası alıyor.

- İki butonun ortak rota ve API zincirini incele.
- HTTP hata kodu, JWT rolü, personel ID, görev sahipliği, organizasyon ve görev durumu kontrollerinden gerçek kök nedeni belirle ve düzelt.
- Atanmış saha personelinin kendi görevini başlatabilmesini, sürdürebilmesini ve tamamlayabilmesini sağla.
- Başkasının görevine erişimi ve yöneticinin saha işlemi yapmasını engellemeye devam et.
- Yetki kontrollerini kaldırma. CRM senkronizasyonunu, Outbox ve mevcut tasarımı koru.

Yalnızca ilgili dosyaları değiştir. Test, build, analyze, migration, sunucu başlatma, commit ve push yapma.



PDD-032.1 olarak arşivle, README güncelle.



Minimum token kullan. Kök nedeni, düzeltmeyi ve değiştirilen dosyaları en fazla 5 maddede bildir.
