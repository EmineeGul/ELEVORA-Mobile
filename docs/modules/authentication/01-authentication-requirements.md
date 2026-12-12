# Kimlik doğrulama gereksinimleri

CRM, kimliğin, şirket üyeliğinin, rollerin ve erişim durumunun sahibidir. Mobile Backend, CRM tarafından doğrulanan kimliği kendi veritabanında eşler ve mobil oturumu yönetir.

| Gereksinimler | PDD-005 kapsamı |
| --- | --- |
| FR-001, FR-002 | Aktif ve mobil erişime açık CRM hesapları için JWT ve oturum. Gerçek CRM doğrulaması servis uçlarının teslimine bağlıdır. |
| FR-003, FR-004, BR-006, BR-007 | Pasif hesap, askıdaki şirket ve kapalı mobil erişim için sunucu tarafı ret. |
| FR-006, FR-007 | Oturum iptali, JWT doğrulaması, refresh rotasyonu ve tekrar kullanım reddi. |
| BR-001–BR-005, DR-001 | Doğrulanmış şirket bağlamı, tenant kapsamlı sorgular ve CRM kaynaklı tek rol. |
| FR-012, FR-013, FR-018–FR-023, FR-026, FR-033–FR-037, FR-043–FR-045, FR-051–FR-056 | Şirket adminine kendine görev atama ve kendi atamasındaki saha işlemlerini yürütme yetkisi. Şirket ve atama kontrolleri ilgili iş modüllerinin servislerinde uygulanacak. |

Kullanıcı kaydı ve davet, CRM hesap yönetimiyle uyumlu ayrı bir PDD gerektirir. FR-005 kapsamındaki mobil yönlendirme ve profil güncelleme işlemleri sonraki modüllerdedir. Adminin kendi tamamladığı işi onaylama kuralı karar bekler.

[Yetki matrisi](04-role-permission-matrix.md) · [PDD-005](../../prompts/005-authentication-authorization-backend.md)
