# PDD-031.2.6 – Onay ve Revizyon İşlem Güvenliği

Proje dizinleri:

- CRM: `C:\crm Bitirme\CRM`
- Mobil: `C:\MOBİL\ELEVORA Mobile`

Mevcut PDD arşivini, `GorevService.java`, mobil onay/revizyon servislerini ve V32–V33 Outbox mekanizmasını incele.

1. CRM onay ve revizyon kararlarının transaction tamamlanmadan mobile gönderilmesi sorununu gider.
2. Uygunsa mevcut Outbox ve otomatik retry mekanizmasını onay/revizyon olaylarına genişlet.
3. Başarısız aktarımda kararın kaybolmasını, mükerrer işlenmesini ve görev durumlarının tutarsız kalmasını önle.
4. Organizasyon, personel, görev sürümü, olay sıralaması ve yetkilendirme kontrollerini koru.
5. Mevcut raporları, fotoğrafları, imzaları, işlem geçmişini ve bakım planı ilişkilerini koru. Aynı onayın bakım kaydını birden fazla tamamlamasını engelle.

**Kurallar:**

- Mevcut katmanlı mimariyi koru.
- Yalnızca gerekli CRM ve mobil backend dosyalarını değiştir.
- Frontend tasarımına dokunma.
- Zorunlu olmadıkça yeni migration oluşturma.
- Migration uygulama; test, build ve analyze çalıştırma.
- Sunucuları başlatma.
- Git commit veya push yapma.
- Promptu PDD arşivine ekle ve README indeksini güncelle.
- Sonraki aşamaya geçme.
- Minimum token harca, yalnızca ilgili dosyaları incele.
- Sonucu en fazla 5 maddede raporla.
