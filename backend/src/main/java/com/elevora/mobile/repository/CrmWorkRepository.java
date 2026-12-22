package com.elevora.mobile.repository;

import com.elevora.mobile.dto.request.CrmWorkEvent;
import java.time.OffsetDateTime;
import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Repository
@Profile("!bootstrap")
public class CrmWorkRepository {
    private final JdbcTemplate db;

    public CrmWorkRepository(JdbcTemplate db) {
        this.db = db;
    }

    public CrmWorkEvent snapshot(long org, long person, long task, String operation) {
        // The transition holds the task row lock through commit. Read the exact persisted timer and event.
        return db.queryForObject("""
                select o.crm_organizasyon_id,g.crm_gorev_id,u.crm_kullanici_id,g.crm_atama_id,
                       u.crm_oturum_surumu,h.id,h.islem_turu,h.islem_tarihi,h.yeni_durum,
                       g.baslama_tarihi,g.birikmis_sure_ms
                from gorevler g join organizasyonlar o on o.id=g.organizasyon_id
                join kullanicilar u on u.organizasyon_id=o.id and u.id=g.atanan_kullanici_id
                join gorev_islem_gecmisi h on h.organizasyon_id=o.id and h.gorev_id=g.id and h.kullanici_id=u.id
                where g.organizasyon_id=? and g.atanan_kullanici_id=? and g.id=? and h.islem_turu=?
                    and g.kabul_eden_id=u.id and g.kabul_tarihi is not null and g.crm_atama_id is not null
                    and u.crm_kullanici_id is not null and u.parola_hash is null and u.crm_oturum_surumu is not null
                    and o.aktif_mi and u.aktif_mi and u.mobil_erisim_aktif_mi
                order by h.id desc limit 1
                """, (rs,i) -> new CrmWorkEvent(rs.getLong(1),rs.getLong(2),rs.getLong(3),rs.getLong(4),
                rs.getLong(5),rs.getLong(6),rs.getString(7),rs.getObject(8,OffsetDateTime.class),
                rs.getString(9),rs.getObject(10,OffsetDateTime.class),rs.getLong(11)),org,person,task,operation);
    }

    public void pending(long org, UUID key, CrmWorkEvent event) {
        pending(org, key, event.operation(), reference(event));
    }

    public void pending(long org, UUID key, String operation, String description) {
        db.update("""
                insert into entegrasyon_kayitlari(organizasyon_id,korelasyon_kimligi,islem_turu,aktarim_yonu,
                    sonuc,hata_aciklamasi,islem_suresi_ms) values (?,?,?,'GIDEN','BELIRSIZ',?,0)
                """, org,key,operation,description);
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void finish(long org, UUID key, CrmWorkEvent event, String error, long millis) {
        finish(org, key, "CRM durum aktarımı doğrulanamadı. " + reference(event), error, millis);
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void finish(long org, UUID key, String description, String error, long millis) {
        int count = db.update("""
                update entegrasyon_kayitlari set sonuc=?, hata_kodu=?, hata_aciklamasi=?, islem_suresi_ms=?
                where organizasyon_id=? and korelasyon_kimligi=? and sonuc='BELIRSIZ'
                """, error == null ? "KABUL" : "HATA", error,
                error == null ? null : description,
                (int)Math.min(millis,Integer.MAX_VALUE),org,key);
        if (count != 1) throw new IllegalStateException("Missing work delivery audit");
    }

    private String reference(CrmWorkEvent event) {
        return "CRM görev #" + event.crmTaskId() + ", mobil işlem #" + event.eventId();
    }
}
