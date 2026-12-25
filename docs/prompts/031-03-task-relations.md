# PDD-031.3 – Görev İlişkilerinin Entegrasyonu

CRM: `C:\crm Bitirme\CRM`\
Mobil: `C:\MOBİL\ELEVORA Mobile`



Yalnızca ilgili görev aktarım DTO, mapper, servis ve mobil veri modellerini incele.

- Müşteri adı, telefon ve adres bilgilerinin null gelmesi sorununu gider.
- Bina ve asansör ID/bilgilerini doğru eşleştir.
- Bakım planı ID ilişkisini tamamla.
- Mobil görev detayını gerçek CRM verilerine bağla.
- Organizasyon izolasyonunu, mevcut Outbox ve retry mekanizmasını koru.
- Eksik verileri uydurma, mevcut tasarımı değiştirme.

Zorunlu olmadıkça migration oluşturma. Migration uygulama. Test, build, analyze, sunucu başlatma, commit ve push yapma.



PDD promptunu arşivle, README indeksini güncelle. PDD-031.2.8 PARTIAL durumunu koru.



Minimum token: tüm projeyi tarama, yalnızca ilgili dosyaları oku, gereksiz açıklama ve refactoring yapma. Sonucu en fazla 5 kısa maddede bildir.
