# PDD-027.3.2 – CRM Kimlik Eşleştirme Güvenliği

Tek görev: Mobil veritabanındaki CRM kimlik eşleştirme kısıtlarını doğrula ve yalnızca eksikse tamamla.

- organizasyonlar.crm_organizasyon_id benzersiz olmalı.
- Kullanıcı eşleştirmesinde organizasyon ID ve crm_kullanici_id birleşimi benzersiz olmalı.
- Mevcut yerel hesapların NULL CRM kimlikleri desteklenmeye devam etmeli.
- Mevcut UNIQUE kısıtlarını tekrar oluşturma.
- Eksik kısıt varsa yeni Flyway migration hazırla. Mevcut migration dosyalarını değiştirme.
- Mevcut kayıtları silme veya otomatik birleştirme.
- Migration çakışma durumunda güvenli şekilde başarısız olmalı.

Yalnızca ilgili AGENTS.md, tablo tanımları ve ilgili migration bölümlerini incele.



Kimlik sağlayıcısını değiştirme. Repo taraması, refactoring, test, build, migration çalıştırma, backend başlatma ve Git işlemi yapma.



Promptu `prompts/Modules/CRM/027-03-02-crm-identity-mapping-constraints.md` dosyasına değiştirmeden kaydet ve indeksi güncelle.



En fazla 4 maddelik kısa sonuç raporu ver ve dur.
