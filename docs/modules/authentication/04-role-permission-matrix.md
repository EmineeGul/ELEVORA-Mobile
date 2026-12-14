# Rol ve yetki matrisi

| İşlem | COMPANY_ADMIN | FIELD_PERSONNEL | Uygulama |
| --- | --- | --- | --- |
| Giriş, yenileme, çıkış ve profil | Kendi kimliği ve oturumu | Kendi kimliği ve oturumu | PDD-005 |
| Şirket yönetimi | `COMPANY_MANAGEMENT`, kendi şirketi | Kapalı | Merkezi yetki mevcut. İş uçları sonraki PDD'lerde. |
| Saha işlemleri | `FIELD_WORK`, kendi şirketindeki atamaları | `FIELD_WORK`, kendi şirketindeki atamaları | Merkezi yetki mevcut. Atama kontrolü sonraki PDD'lerde. |
| Görev oluşturma / atama | Kendi şirketinde, kendisi dahil | Kapalı | Planlandı |
| Bakım İşlemi | PDD-011 erişimi bulunmuyor | Kendi atamasında | PDD-011 |
| Arıza ve Servis İşlemi | Kendi şirketinde kendisine atanmış arıza ve servis kontrolü | Kendi şirketinde kendisine atanmış arıza ve servis kontrolü | PDD-012 ve PDD-012-B |
| Ayrıntılı fotoğraf yükleme ve imza | Planlandı | Planlandı | Sonraki modüller |
| Görev onayı / düzeltmeye gönderme | Kendi şirketinde, kendi işi için kural açık | Kapalı | Planlandı |
| Personel / şirket raporu | Kendi şirketinde | Kapalı | Planlandı |
| Bildirimler | Yetkili şirket olayları ve kendi olayları | Kendi atama ve işlem olayları | Planlandı |

Super Admin CRM Web kapsamındadır. Merkezi method security işlev iznini uygular. Tenant koşulu repository sorgusunda, atama ve iş durumu koşulları ilgili servis işleminde ayrıca uygulanır.

[Kararın gereksinim eşlemesi](01-authentication-requirements.md) · [Roller](../../06-user-roles-and-permissions.md)
