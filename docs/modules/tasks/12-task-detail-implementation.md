# PDD-010 — Uygulama

Flutter ekranı `screens/tasks/task_detail_screen.dart` ve `task_detail_sections.dart` dosyalarındaki gerçek widget'larla oluşturuldu. Ortak AppBar detay başlığı, geri düğmesi ve bildirim rozetiyle genişletildi. Sabit alt gezinme çubuğu kullanılır. Kartlar dikey kayar, işlem alanı sabit kalır. Görev ikonu, etiket renkleri ve tarih sunumu liste ile paylaşılır.

| Kaynak | Değişiklik |
| --- | --- |
| `TaskDetail.java`, `TaskController.java`, `TaskService.java`, `TaskServiceImpl.java`, `TaskMapper.java` | Detay DTO'su, REST uçları, başlatma kuralları ve yanıt eşlemesi |
| `TaskRepository.java`, `DashboardRepository.java` | Yetkili okuma, satır kilidi, başlatma geçmişi ve ortak mobil durum |
| `task_detail.dart`, `task_detail_provider.dart`, `task_detail_repository.dart`, `task_api.dart`, `auth_failure.dart` | Detay ve geçmiş modelleri, yetkili istekler, yeniden sorgu ve hata karşılıkları |
| `main.dart`, `field_personnel_screen.dart`, `app_shell.dart`, `dashboard_provider.dart`, `task_list_provider.dart` | Bağımlılık bağlantısı, detay gezinmesi ve başlatma sonrasında ekran yenileme |
| `task_detail_screen.dart`, `task_detail_sections.dart`, `task_presentation.dart`, `task_list_card.dart` | Detay bileşenleri, sabit işlem alanı ve ortak kart sunumu |
| `AuthenticationIntegrationTests.java`, `TaskServiceTests.java`, `task_detail_test.dart`, `dashboard_test.dart` | PostgreSQL entegrasyonu, durum uygunluğu, gezinme ve Flutter işlemleri |

Stitch referansındaki müşteri ve asansör adları yerine şemadaki gerçek referans numaraları gösterilir. Telefon, adres, koordinat, asansör teknik detayları, tahmini süre ve yönetici referans belgesi mevcut yerel şemada yoktur. Arama/yol tarifi için eksik veri mesajları gösterilir. Ayrı bir yönetici notu kaynağı bulunmaz; gerçek iade açıklaması mevcutsa turuncu kartta gösterilir. Güvenli dosya sunucusu yoktur. Saha fotoğrafı dosya bilgileri gösterilir ve ön izleme için bir içerik bağlantısı üretilmez.

Müşteri ve asansör referansları ayrı geçici rotalara gider. Bakım, arıza, servis, düzeltme ve rapor işlemleri tür ve durum bilgisiyle sonraki modül için geçici hedefleri açar.

Başlatma sonrasında detay sunucu yanıtıyla güncellenir. Ana sayfa özeti yeniden alınır. Görev listesi önceki arama, filtre ve sıralamayla yüklü sayfalara kadar yeniden sorgulanır. Sorgu sonucu küçülürse kaydırma yeni listenin sınırlarına uyar.

Yerel kullanımda `backend` altında `mvn spring-boot:run`, `frontend` altında `flutter run -d <cihaz-kimliği>` çalıştırılır.
