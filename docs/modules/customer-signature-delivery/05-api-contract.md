# Teslim API sözleşmesi

Bearer oturumu kullanılır. Aşağıdaki yollar /api/tasks/{id}/delivery köküne eklenir. Başarı kodu 200'dür.

| Yöntem | Yol | İşlem |
| --- | --- | --- |
| GET | kök veya /readiness | Son sürüm, alanlar, durum, beyan, zamanlar, checks ve ready |
| PUT | /draft | Form taslağını yeni sürüm olarak saklar |
| POST | /signature | Beyan ve Base64 PNG ile imzayı saklar |
| POST | /unsigned | Gerekçeli girişimi saklar |
| GET | /signatures/{signatureId}/image | Yetkili kullanıcıya png alanında Base64 içerik, Cache-Control no-store |

Yazma gövdesinde report nesnesi version (teknik form), reportVersion, lockVersion, contentHash ve deliveryVersion taşır. İlk teslim sürümü 0'dır. fields içinde unsigned, name (200), authority (50), other (250), phone (32), comment (2000), reason (80), explanation (1000) ve evidenceId (UUID) bulunabilir. Yalnız imzada accepted true, declarationVersion ve png iletilir.

Yanıtta version yeni teslim sürümüdür. reportHash ve reportVersion ekranın açıldığı raporla eşleşmelidir. checks içindeki null uygulanmayan kontroldür. changed güncelliğini kaybetmiş kaydı belirtir. Gönderim için POST /api/tasks/{id}/submit doğrudan report içindeki beş alanı alır. Bekleyen onayın content.delivery.status alanı SIGNED veya UNSIGNED olur.

400 geçersiz DTO, 401 oturum, 403 rol, 404 bulunamayan veya erişilemeyen kayıt, 409 sürüm çakışması, 422 eksik iş koşulu veya geçersiz imza, 503 depolama veya bütünlük hatası. Çakışmada raporu yeniden açın.
