PDD-031.2.3 – Personel değişikliği



CRM GorevService.java ve mobil CrmAssignmentRepository.java üzerinden mevcut yeniden atama akışını düzelt.

- Başlamış veya onay bekleyen görevlerde yeniden atamayı engelle.
- Uygun görevlerde eski personelin erişimini kapat.
- Yeni personelin görev ve kabul durumunu doğru sıfırla, bildirim oluştur.
- Geçmiş kayıtları, tenant ve sürüm kontrollerini koru.
- Aktarımı CRM commit sonrasında yap.

Sadece ilgili metotları ve geçerli AGENTS.md talimatlarını oku. Gereksiz tarama, refactoring, test, build, analyze, commit ve push yapma. Promptu arşivle, indeksi güncelle. 3 maddelik rapor ver ve dur.
