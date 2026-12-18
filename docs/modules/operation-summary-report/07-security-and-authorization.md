# Erişim sınırları

| Yetki | Saha personeli | Şirket yöneticisi |
|---|---|---|
| Atanmış bakım raporu | Evet | Hayır |
| Atanmış arıza ve kontrol raporu | Evet | Evet |
| Başka personelin raporunu düzenleme | Hayır | Hayır |
| Başka personelin bekleyen gönderimini inceleme | Hayır | Mevcut şirket onay kuyruğu üzerinden |
| Kendi gönderimini onaylama | Hayır | Hayır |

Her istekte atama kontrol edilir. Yazmada organizasyon, görev ve kullanıcıya göre görev satırı kilitlenir. Raporun kullanıcı ve görev bağlantıları bileşik yabancı anahtarlarla sınırlandırılır. SQL değerleri parametrelerle iletilir. Dosya üst verilerinde depolama yolu bulunmaz. Ön izleme mevcut yetkili dosya endpointini kullanır. SHA-256 içerik değişikliği kontrolü içindir.
