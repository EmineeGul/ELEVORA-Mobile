# PDD-024.2 – Backend Profil ve Personel Veri Servisi

Yalnızca oturum açmış kullanıcının profil ve personel bilgilerini sağlayan salt okunur backend servisini geliştir.



Mevcut profil endpointi varsa yeniden kullan ve gerekli alanları genişlet. Yoksa `GET /api/profile/me` endpointini oluştur.

## Döndürülecek bilgiler

- Kullanıcı kimliği.
- Ad ve soyad.
- E-posta ve telefon.
- Şirket adı.
- Personel kodu.
- Departman ve pozisyon.
- Kullanıcı rolü.
- Hizmet bölgesi.
- Hesap durumu.
- Bu ay tamamlanan görev sayısı.
- Bu ay tamamlanan bakım sayısı.
- Bu ay tamamlanan arıza ve servis sayısı.

İstatistikleri organizasyonun saat dilimine göre hesapla. Yalnızca oturum açmış kullanıcının tamamlanan görevlerini dahil et.



Mevcut olmayan alanları null döndür. Sahte personel veya şirket bilgisi oluşturma.



Kullanıcı kimliğini doğrulanmış oturumdan al. Başka kullanıcıların bilgilerine erişilmesini engelle. Organizasyon izolasyonunu koru.



Parola, JWT, refresh token veya hassas oturum bilgilerini yanıta ekleme.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili AGENTS.md, kullanıcı, organizasyon, kimlik doğrulama ve görev sorgusu dosyalarını incele.
- Mevcut repository ve service altyapısını yeniden kullan.
- Flutter dosyalarını değiştirme.
- Yeni tablo, migration veya bağımlılık oluşturma.
- Gereksiz refactoring yapma.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Maven, analyze veya build çalıştırma.
- Backend ve emülatör başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Profile/024-02-profile-personnel-data-api.md`



Prompt indeksini güncelle. En fazla 5 maddelik kısa sonuç raporu ver. Veri sınırlılıklarını belirt ve dur.



PDD-024.3 aşamasına geçme.
