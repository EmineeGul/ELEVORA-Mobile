# PDD-009 — Görevlerim mimarisi

Flutter tarafında `TaskListScreen` ve filtre paneli, `TaskListProvider` üzerinden `TaskRepository` ve `TaskApi` ile haberleşir. Ortak HTTP istemcisi ve mobil oturum yenilemesi kullanılır. Provider aktif sorguyu, sayfaları, arama gecikmesini, istek sürümünü ve hata durumlarını yönetir. Ortak `AppShell` altındaki `IndexedStack` sekme durumunu korur. Provider saha personeli rotasıyla birlikte kaldırılır.

Backend akışı `TaskController → TaskServiceImpl → TaskRepository → PostgreSQL` şeklindedir. Parametreli sorgular mevcut Spring JDBC altyapısını kullanır. Sayaçlar durum dışındaki filtrelerden elde edilir. Sayfalı liste sorgusu kontrol listesi ve son onay durumunu topluca okur. Bildirim sayısı ve saat dilimi dashboard sorgularından gelir. Sayaçlar ve kayıtlar aynı `REPEATABLE READ` işlemi içinde hesaplanır. `TaskMapper` API DTO'sunu üretir.

Bearer filtresi oturumu, cihazı, kullanıcıyı ve şirketi doğrular. Servis `FIELD_PERSONNEL` rolünü zorunlu tutar. Liste, sayaç ve müşteri sorguları doğrulanmış oturumun şirket ve kullanıcı kimliğiyle sınırlandırılır. Kontrol listesi ve onay ilişkileri organizasyon ve görev üzerinden bağlanır.
