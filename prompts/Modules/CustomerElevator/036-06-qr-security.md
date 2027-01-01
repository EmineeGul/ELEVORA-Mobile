CRM: `C:\crm Bitirme\CRM`\
Mobil: `C:\MOBİL\ELEVORA Mobile`



PDD-036.02–036.05 QR altyapısını güvenlik ve hata yönetimi açısından incele, tespit edilen eksikleri düzelt.

- Geçersiz, yabancı, değiştirilmiş ve silinmiş cihaz QR kodları.
- Organizasyonlar arası erişim, yetkisiz teknisyen ve görev kapsamı.
- Süresi dolmuş oturum ve servis kimliği güvenliği.
- Mükerrer tarama, eşzamanlı istek ve bağlantı kesintisi.
- Kamera izni reddi, arka plana geçiş ve kamera kaynaklarının serbest bırakılması.
- Hassas veri sızıntısı, API hata mesajları ve log güvenliği.
- QR üzerinden yetkisiz görev başlatma veya tamamlama engeli.

Mevcut güvenlik kurallarını gevşetme. Sahte veri kullanma. Yalnız gerekli düzeltmeleri yap.



PDD-036.06 arşivle; README, Security, base.md ve authz.md güncelle.



Yeni bağımlılık ve migration için önce onay iste. Test, build, migration uygulama, sunucu ve Git işlemi yapma. Minimum token kullan. PASS/PARTIAL/BLOCKED bildir.
