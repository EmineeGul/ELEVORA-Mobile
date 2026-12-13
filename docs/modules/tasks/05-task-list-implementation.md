# PDD-009 — Uygulama

| Kaynak | Sorumluluk |
| --- | --- |
| Flutter `screens/tasks/`, `widgets/task_list_card.dart` | Liste, filtre paneli, arama, kart sunumu, sıralama ve liste durumları |
| Flutter `models/task_list.dart`, `services/task_api.dart`, `repositories/task_repository.dart`, `providers/task_list_provider.dart` | REST sözleşmesi, yetkili istek, sayfalama, 350 ms arama gecikmesi ve eski yanıt koruması |
| Flutter `main.dart`, `screens/dashboard/` | Saha rotasına bağımlılık sağlama, ana sayfa geçişleri, sabit navigasyon ve geçici detay rotası |
| Backend `TaskController`, `TaskService`, `TaskServiceImpl`, `TaskRepository`, `TaskMapper`, `TaskQuery`, `TaskPage` | Liste ve müşteri uçları, erişim, doğrulama, sorgu ve DTO dönüşümü |

Stitch yerleşimi ortak tema ve sabit çubuklarla uygulandı. Kritik görev kırmızı çizgi, yüksek öncelik turuncu etiket ve ikon kullanır. Kartın tamamı dokunulabilir. Yön oku, tek filtre düğmesi ve yatay hızlı filtreler dar ekranda alan kazandırır. Kartlar dinamik büyür ve uzun açıklamalar özetlenir.

Müşteri ve asansör için mevcut referanslar gösterilir. Şemada ad, adres, konum ve planlanan bitiş bulunmaz. Son tarih teslim sınırı olarak kullanılır. Sayfalama liste sonuna yaklaşınca tetiklenir. Elle yükleme ve tekrar deneme işlemleri listenin altında bulunur.

Toplam ve günlük bölüm Bugün, özet kartları Bugün ile ilgili grup, Acil Görevler aktif yüksek ve kritik, Görevlerim hızlı işlemi varsayılan listeyi açar. Normal sekme geçişlerinde sorgu ve kaydırma konumu korunur.

Yerel kullanımda `backend` dizininde `mvn spring-boot:run`, `frontend` dizininde `flutter run -d <cihaz-kimliği>` çalıştırılır. Android debug adresi `http://10.0.2.2:8082` olarak yapılandırılmıştır.
