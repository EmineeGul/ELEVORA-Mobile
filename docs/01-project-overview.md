# ELEVORA Mobile proje kapsamı

ELEVORA Mobile, ELEVORA CRM'de yönetilen asansör bakım ve teknik servis süreçlerini Android cihazlara taşır. Şirket yöneticileri web üzerinden görev atar ve mevcut hesaplarıyla mobil uygulamayı da kullanabilir. Saha personeli kendisine atanan işleri telefondan yürütür. Sahada kaydedilen sonuçlar CRM'deki aynı iş kayıtlarına yansır.

## İlk sürüm kapsamı

- Mevcut şirket ve tanımlı saha hesaplarıyla mobil erişim ve role uygun ana sayfa.
- Görev oluşturma, atama, sahada yürütme, kontrol listesi, dosya ekleme, geçmiş ve yönetici onayı.
- Atanmış bakım ve arıza işlemlerinin yürütülmesi, saha notları, bakım malzemeleri, fotoğraflar ve müşteri imzası.
- Yetki kapsamında müşteri ve asansör bilgileri, bildirimler ve kişisel profil işlemleri.

## İlk sürüm kapsamı dışında

Süper admin paneli, yeni şirket oluşturma, platform lisans ve abonelik yönetimi, şirket ödeme ve faturalaması, satış fırsatları, teklif ve sözleşme yönetimi, WhatsApp entegrasyonu, yapay zekâ destekli müşteri kaybı analizi ve bağımsız depo ve stok hareketi yönetimi.

## Projenin durumu

Flutter/Dart ve Spring Boot/Java 17 başlangıç projeleri ile PDD-001 katmanlı mimarisi mevcuttur. Veri altyapısında PostgreSQL 17 planlanmıştır. PDD-002 proje kapsamını ve kabul ölçütlerini belgeler. Uygulama işlevleri ve CRM entegrasyonu sonraki aşamalarda geliştirilecektir.

Çevrimdışı veri yazma ve otomatik senkronizasyon, çoklu personel ataması ve bağımsız iş emri modülünün kapsamı açık kararlardır. Teknik seçenekler [CRM entegrasyon analizinde](08-crm-integration-analysis.md) yer alır.
