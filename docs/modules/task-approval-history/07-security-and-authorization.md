# Güvenlik ve yetkiler

FIELD_PERSONNEL oturumdaki organizasyon ve güncel atama ile sınırlandırılır. COMPANY_ADMIN aynı koşullarla yalnız arıza ve kontrol görevlerini görür. Mevcut yönetici onay API'leri ayrı kalır.

Gönderim sorgusu organizasyon, görev, güncel atanan, gönderen ve gönderim kimliğini birlikte denetler. Devirden sonra eski personel görevi açamaz. Yeni personel önceki göndericinin kişisel rapor, PDF veya değerlendirme içeriğini alamaz. Eski görev detayı sorgusunda da önceki göndericinin açıklaması korunur.

Listede imza görseli, dosya yolu, PDF veya tam rapor gövdesi bulunmaz. İmza görseli için PDD-019 erişim sınırları geçerlidir. Bu modül rapora imza görüntüsü yerleştirmez.

İstemci yönlendirmeleri izlemez. HTTP durumu, MIME, uzunluk, PDF başlığı ve sonu denetlenir. Sunucu güvenli kimliklerden dosya adı oluşturur. Cihazda kullanıcı kayıt konumunu kendisi seçer. Dışa aktarılan belge erişim devrinden sonra uzaktan geri alınamaz. Paylaşım otomatik başlatılmaz.
