# PDD-028.6 – Güvenli Token Saklama Kontrolü

Proje: C:\Mobil\ELEVORA Mobile



**Tek görev:** Mevcut cihaz üzerindeki güvenli token saklama altyapısını incele ve yalnızca tespit edilen güvenlik eksiklerini gider.



Gereksinimler:

- Mevcut Android Keystore ve AES/GCM tabanlı güvenli saklama altyapısını koru.
- Şifreleme anahtarlarının Android Keystore içerisinde tutulduğunu doğrula.
- Access ve refresh tokenların açık metin olarak dosyalara, SharedPreferences alanlarına veya loglara yazılmadığını kontrol et.
- AES/GCM kullanımında güvenli ve benzersiz nonce/IV üretimini kontrol et.
- Token rotation sonrasında access ve refresh token çiftinin tutarlı ve atomik şekilde saklanmasını sağla.
- Yarım kalan kayıt işlemlerinde eski ve yeni tokenların karışmasını engelle.
- Android yedekleme mekanizmasının hassas oturum verilerini dışarı aktarmasını engelle.
- Güvenli depolama okuma ve şifre çözme hatalarını doğru yönet.
- Oturum kapatıldığında ilgili hassas oturum bilgilerinin temizlenmesini doğrula.
- Geçici bağlantı hatalarında güvenli depolamadaki tokenları silme.
- PDD-028.4 ve PDD-028.5 davranışlarını koru.
- Mevcut altyapı güvenliyse gereksiz kod değişikliği yapma.
- Flutter Secure Storage paketini izinsiz ekleme. Mevcut altyapı yetersizse gerekçesini raporla.
- Uygulama başlangıcındaki oturum geri yükleme davranışını değiştirme; sonraki aşamaya bırak.
- Backend ve CRM tarafını değiştirme.

**Token tasarrufu kuralları:**

- Yalnızca token saklama, ilgili Android native kodları, yedekleme yapılandırması ve gerekli auth dosyalarını, geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Gereksiz refactoring yapma.
- Yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Commit veya push yapma.
- Gerçek token ve şifreleme anahtarı değerlerini raporlama.

Promptu mevcut PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver:

1. Mevcut güvenli saklama altyapısının durumu.
2. Tespit edilen güvenlik eksikleri.
3. Yapılan gerekli düzeltmeler.
4. Değiştirilen dosyalar.
5. Bekleyen doğrulamalar ve teknik sınırlamalar.

Görev tamamlandığında dur. Sonraki aşamaya geçme.
