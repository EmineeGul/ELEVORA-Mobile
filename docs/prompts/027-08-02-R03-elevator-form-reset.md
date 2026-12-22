# PDD-027.8.2-R03 – Asansör Oluşturma Formunun Sıfırlanma Hatası

Proje: C:\crm Bitirme\CRM



**Tek görev:** Yeni asansör oluşturma ekranında kullanıcı bilgileri girerken form alanlarının kendiliğinden sıfırlanması sorununu gider.

- Yalnızca asansör oluşturma formunu, ilgili üst bileşenleri ve veri yenileme mekanizmasını incele.
- Özellikle son eklenen 5 saniyelik polling, useEffect, form state, bileşenin yeniden mount edilmesi ve değişen key değerlerini kontrol et.
- Sorunun gerçek nedenini belirle.
- Kullanıcı form doldururken arka plandaki veri yenilemeleri girilen bilgileri silmemeli.
- Form yalnızca başarılı kayıt, kullanıcı tarafından iptal veya açık sıfırlama işlemi sonrasında temizlenmeli.
- Başarısız kayıt işleminde girilen bilgiler korunmalı.
- CRM ve mobil görev senkronizasyonunu bozma.
- Gerekli otomatik veri yenilemelerini tamamen kaldırma.
- Mevcut ekran tasarımını ve backend iş mantığını değiştirme.

**Kurallar:**

- Tüm repoyu tarama.
- Yalnızca ilgili dosyaları ve geçerli AGENTS.md dosyalarını incele.
- Gereksiz refactoring yapma.
- Yeni bağımlılık ekleme.
- Test veya build çalıştırma.
- Çalışan süreçleri durdurma.
- Commit veya push yapma.

Promptu PDD arşivine kaydet ve README indeksini güncelle.



En fazla 5 maddelik kısa rapor ver. Kök nedeni, yapılan düzeltmeyi ve değiştirilen dosyaları belirt.



Bu görev tamamlandığında dur.
