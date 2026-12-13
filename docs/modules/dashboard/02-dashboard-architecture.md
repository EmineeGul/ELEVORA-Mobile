# PDD-008 — Ana sayfa mimarisi

Flutter akışı DashboardScreen → DashboardProvider → MobileDashboardRepository → DashboardApi → ApiClient şeklindedir. Oturumlu istek mevcut MobileAuthRepository üzerinden erişim tokenı alır. HTTP 401 mevcut ortak token rotasyonuna gider ve istek bir kez tekrarlanır. Oturum doğrulanamazsa giriş ekranına dönülür. Bağlantı ve sunucu hataları ana sayfada yeniden denemeye izin verir.

Spring Boot akışı DashboardController → DashboardService → DashboardRepository şeklindedir. DashboardMapper, sorgu izdüşümünü API yanıtına çevirir. Servis, FIELD_PERSONNEL rolünü denetler ve kimlikleri TenantContext üzerinden alır. Görev ve bildirim sorgularının her biri şirket ve kişi ile sınırlandırılır. Okuma işlemlerinin aynı anlık görünümü kullanması için PostgreSQL işlemi repeatable read düzeyindedir.

Uygulama mevcut V1–V3 şemasını ve kimlik doğrulama altyapısını kullanır. Pasif CRM entegrasyonu ve mevcut yapılandırma korunur.
