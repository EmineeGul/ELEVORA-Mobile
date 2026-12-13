# PDD-008 — Uygulama

Flutter ekranı gerçek oturum profilinden ad, soyad, şirket ve saha rolünü gösterir. Profil fotoğrafı mevcut kimlik sözleşmesinde yer almadığı için avatar baş harfleri kullanır. Tarih ve görev saatleri Türkçe gösterilir. Sıfır görevde ilerleme %0 olur.

| Kaynak | Bileşenler |
| --- | --- |
| `widgets/app_shell.dart` | Sabit üst ve alt çubuklar, beş sekme ve IndexedStack |
| `widgets/dashboard_cards.dart` | Kart yüzeyi, istatistik, ilerleme, başlık, hızlı işlem ve durum kartı |
| `widgets/dashboard_task_cards.dart` | Acil ve günlük görev sunumu, bakım kartı, durum ve öncelik etiketleri |
| `screens/dashboard/` | Karşılama, kaydırılabilir bölümler, geçici modül hedefleri ve çıkış |

Şema müşteri ve asansör için referans kimliği sağlar. İsim, konum ve bakım alt türü yerel görev şemasında bulunmadığı için kartlarda mevcut referanslar ve görev başlığı kullanılır. Görseldeki örnek kullanıcı ve görevler uygulamaya eklenmez. Test fixture kayıtları yalnızca izole PostgreSQL test kümesinde oluşturulur.

Yerel kullanımda backend dizininde `mvn spring-boot:run`, frontend dizininde `flutter run -d <cihaz-kimliği>` çalıştırılır. Android emülatörünün varsayılan debug adresi `10.0.2.2:8082` değeridir.
