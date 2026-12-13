# PDD-010 — Görev Detayı mimarisi

Flutter görev kimliğini ortak saha personeli kabuğunda `TaskDetailProvider` üzerinden `TaskDetailRepository` ve `TaskApi` katmanlarına iletir. HTTP, token yenileme ve oturum geçersizliği mevcut altyapıdan gelir. Ayrıntı kabuğun ek bir sayfasıdır. Görevler sekmesi aktif görünür ve önceki sayfa bellekte kalır. Başlatma tamamlanana kadar detaydan ayrılma engellenir.

Backend `TaskController → TaskServiceImpl → TaskRepository → PostgreSQL` akışını genişletir. DTO ve mapper ortak görev satırını, planlama bilgilerini, yetkili ilişkileri ve geçmişi birleştirir. Liste, ana sayfa ve detay, mobil çalışma durumunun ortak sunumunu kullanır. Detay ve liste aynı bakım ilerlemesi sorgusunu ve gecikme hesabını paylaşır.

JWT filtresi aktif kullanıcıyı, şirketi ve oturumu kontrol eder. Servis saha personeli rolünü zorunlu tutar. Görev çözümleme şirket ve atanan personel kimlikleriyle sınırlandırılır. Geçmiş, kontrol listesi, onay ve fotoğraf sorguları doğrulanmış görev bağlamından türetilir.
