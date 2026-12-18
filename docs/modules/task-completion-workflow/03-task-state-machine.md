# Görev durumları

```mermaid
stateDiagram-v2
  [*] --> atandi
  atandi --> devam_ediyor : Başlat
  devam_ediyor --> Ara : Ara ver
  Ara --> devam_ediyor : Devam et
  devam_ediyor --> onay_bekliyor : Gönder
  sorun_devam_ediyor --> onay_bekliyor : Aktif müdahaleyi gönder
  onay_bekliyor --> duzeltme_bekliyor : Açıklamalı iade
  duzeltme_bekliyor --> devam_ediyor : Revizyona başla
  onay_bekliyor --> tamamlandi : Onay
  tamamlandi --> [*]
```

Ara yalnızca sayaç durumudur. İlk başlatmada atandi ve CALISILIYOR birlikte devam_ediyor olarak sunulur. Gönderimden itibaren yerel gorevler kaydındaki crm_durumu güncellenir. CRM bağlantısı kurulmaz. Taslak kayıtları durumu değiştirmez.
