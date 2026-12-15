# İş kuralları

| İşlem | FIELD_PERSONNEL | COMPANY_ADMIN |
|---|---|---|
| Atanmış bakım | Form yetkisine göre | Yasak |
| Atanmış arıza ve servis | Form yetkisine göre | Form yetkisine göre |
| Başka atama veya organizasyon | Yasak | Yasak |
| Kapalı formda değişiklik | Yasak | Yasak |

Miktar 0'dan büyük ve en çok 999999999,999 olabilir. Bölünemez birimlerde tam sayı, diğerlerinde en fazla üç ondalık basamak kabul edilir. Backend BigDecimal, Flutter binde birim cinsinden tam sayı kullanır. Toplamlar birimlere göre ayrılır. PART satırı tek kullanımdır. NEED miktarı toplama girmez.

Hayır seçimi varken kullanım veya değişim kaydı eklenemez. Aktif kullanım varken Hayır reddedilir. Değişim nedeni, eski parça adı, durum ve işlem zorunludur. Diğer seçimi açıklama gerektirir. Takip edilen parçalarda seri sayısı miktara eşittir. Sökülmüş seriler geçmişte korunur. Stok hareketi, otomatik satın alma, güvenlik kararı veya ek tamamlanma koşulu oluşturulmaz.
