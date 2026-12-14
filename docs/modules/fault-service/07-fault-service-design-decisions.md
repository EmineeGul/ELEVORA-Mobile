# PDD-012 tasarım kararları

- Arıza ve servis ortak ekranda, göreve göre değişen başlık ve teşhis/servis alanlarıyla sunulur. Uzun kontrol ve müdahale bölümleri açılır. Ortak bakım kartı, süre bileşeni ve beş sekmeli alt navigasyon kullanılır.
- Kaynak müşteri bildirimi görev açıklamasından salt okunur gösterilir. Müşteri ve asansör adları, bildirim kanalı, konum ve iletişim kaydı bulunmadığında sahte değer üretilmez.
- Üç durumlu güvenlik sınıflandırması boş bırakılabilen PostgreSQL boolean alanıdır. Yeni ve geçmiş maddeler sınıflandırılana kadar NULL kalır. Sınıflandırma taslak girdisi değildir.
- Gerçekleştirilemedi, Uygulanamaz ve Başarısız ayrı kodlardır. Gerekçeli Gerçekleştirilemedi kayıt ilerlemesine girer. Güvenli kullanım önerisi için başarılı kontrol olarak değerlendirilmez.
- V5 harici kimlikler için NULL kabul eder. Yerel PK ve CRM kimlikli kayıtların mevcut UNIQUE davranışı korunur.
- Uzun form metin alanları için 1000, bileşen için 200 ve arıza kodu için 80 karakter sınırı kullanılır. Müdahale sonucu, görev durumu ve kullanım önerisi ayrı verilerdir.
- PDD-012-B onayıyla şirket yöneticisi için kendi atamalarına özel liste ve görev uçları eklendi. Mevcut yönetici görüntüleme yetkileri ve saha personelinin genel görev uçları korunur. Form işlemleri iki rol için aynı teknik kuralları uygular. Bakım API'si PDD-011 kapsamındaki saha personeli rol şartını korur.

[Onayların tam metni](../../prompts/012-A-fault-service-business-rule-decisions.md)
