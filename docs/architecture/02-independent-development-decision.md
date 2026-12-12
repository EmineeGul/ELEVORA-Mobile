# PDD-007-B bağımsız geliştirme kararı

ELEVORA Mobile, geliştirme boyunca kendi Flutter uygulaması, Spring Boot backend'i ve PostgreSQL veritabanıyla çalışır. Kimlik doğrulama ve yetkiler mobil veritabanından çözülür. CRM entegrasyonu, mobil modüller tamamlandıktan sonraki proje aşamasına ertelendi. Önceki PDD'ler ve CRM test hesabı çalışmaları tarihsel kayıttır.

Mobil backend şu aşamada CRM'e bağlanmaz. Kaynakta korunan CRM adaptörü Spring bileşeni olarak yüklenmez. Yerel sağlayıcıdan reddedilen girişte alternatif sağlayıcı denenmez. Gelecekteki eşleme için CRM kimlik sütunları ve dolu değerlerdeki benzersizlik korunur. Yerel kayıtlar bu sütunlarda `NULL` kullanır. [Yerel kimlik doğrulama](../modules/authentication/15-local-authentication-architecture.md)
