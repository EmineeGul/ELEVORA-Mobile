PDD-031.2.4-A – Kalıcı aktarım kuyruğu

CRM backend'de MobileAssignmentTransfer ve ilgili görev transaction metotlarını incele.

Atama, düzenleme, iptal ve yeniden atama olaylarını CRM iş işlemiyle aynı transaction içinde kalıcı aktarım kuyruğuna kaydet. Mevcut kuyruk varsa kullan, yoksa gerekli minimal Flyway migration oluştur. Olay kimliği, organizasyon, görev sürümü, veri içeriği ve aktarım durumu saklansın. Mükerrer kayıtları engelle.

Otomatik tekrar ve frontend sonraki aşamaya kalsın.

Sadece ilgili metotları ve AGENTS.md dosyasını oku. Gereksiz tarama yapma. Migration uygulama, test, build, refactoring, commit ve push yapma. Promptu arşivle, indeksi güncelle. 3 maddelik rapor ver ve dur.
