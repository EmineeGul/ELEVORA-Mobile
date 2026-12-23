package com.elevora.mobile.repository;

import com.elevora.mobile.dto.response.CrmAssignment;
import java.time.OffsetDateTime;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
@Profile("!bootstrap")
public class CrmAssignmentRepository {
    private final JdbcTemplate db;

    public java.util.Optional<MaintenanceRepository.Scope> fieldScope(
            com.elevora.mobile.dto.request.CrmFieldQuery q) {
        return db.query("""
                select g.organizasyon_id, g.atanan_kullanici_id, g.id
                from gorevler g
                join organizasyonlar o on o.id=g.organizasyon_id
                join kullanicilar u on u.organizasyon_id=o.id and u.id=g.atanan_kullanici_id
                where o.crm_organizasyon_id=? and g.crm_gorev_id=? and u.crm_kullanici_id=?
                  and g.crm_atama_id=? and g.kabul_eden_id=u.id and g.kabul_tarihi is not null
                  and o.aktif_mi and u.aktif_mi and u.mobil_erisim_aktif_mi and u.parola_hash is null
                """, (r,i) -> new MaintenanceRepository.Scope(r.getLong(1),r.getLong(2),r.getLong(3)),
                q.crmOrganizationId(),q.crmTaskId(),q.crmUserId(),q.assignmentId()).stream().findFirst();
    }

    public record Owner(long crmOrganizationId, long crmTaskId, long crmUserId, Long assignmentId,
                        long version, long sessionVersion, boolean ready, OffsetDateTime acceptedAt) {}

    public java.util.Optional<Owner> owner(long organization, long person, long task, boolean lock) {
        return db.query("""
                select o.crm_organizasyon_id,g.crm_gorev_id,u.crm_kullanici_id,g.crm_atama_id,g.crm_version,
                       u.crm_oturum_surumu, g.crm_durumu='atandi' and g.mobil_durumu='TASLAK'
                       and g.baslama_tarihi is null, g.kabul_tarihi
                from gorevler g join organizasyonlar o on o.id=g.organizasyon_id
                join kullanicilar u on u.organizasyon_id=o.id and u.id=g.atanan_kullanici_id
                where g.organizasyon_id=? and g.atanan_kullanici_id=? and g.id=?
                  and o.crm_organizasyon_id is not null and o.aktif_mi and u.aktif_mi and u.mobil_erisim_aktif_mi
                  and u.crm_kullanici_id is not null and u.crm_oturum_surumu is not null and u.parola_hash is null
                """ + (lock ? " for update of g" : ""), (rs, row) -> new Owner(rs.getLong(1),rs.getLong(2),
                rs.getLong(3),rs.getObject(4,Long.class),rs.getLong(5),rs.getLong(6),rs.getBoolean(7),
                rs.getObject(8,OffsetDateTime.class)), organization, person, task).stream().findFirst();
    }

    public boolean recordAcceptance(long organization, long person, long task, long assignment, OffsetDateTime date) {
        int changed = db.update("""
                update gorevler set crm_atama_id=?, kabul_eden_id=?, kabul_tarihi=?, guncellenme_tarihi=current_timestamp
                where organizasyon_id=? and id=? and atanan_kullanici_id=? and kabul_tarihi is null
                    and crm_durumu='atandi' and mobil_durumu='TASLAK' and baslama_tarihi is null
                """, assignment, person, date, organization, task, person);
        if (changed != 1) return false;
        db.update("""
                insert into gorev_islem_gecmisi (organizasyon_id,gorev_id,kullanici_id,islem_turu,islem_tarihi)
                values (?,?,?,'GOREV_KABUL_EDILDI',?)
                """, organization, task, person, date);
        return true;
    }

    public CrmAssignmentRepository(JdbcTemplate db) {
        this.db = db;
    }

    public void lock(long task) {
        db.queryForObject("select pg_advisory_xact_lock(?)", (rs, row) -> true, task);
    }

    // Called under the assignment advisory lock and the same transaction as assign().
    public void appendMaintenanceChecks(long organization, long user, CrmAssignment task) {
        var target = db.queryForList("""
                select id from gorevler
                where organizasyon_id=? and atanan_kullanici_id=? and crm_gorev_id=?
                  and crm_atama_id=? and crm_version=? and gorev_turu='bakim'
                  and crm_durumu not in ('onay_bekliyor','tamamlandi','kapatildi','iptal_edildi')
                for update
                """, Long.class, organization, user, task.crmTaskId(), task.assignmentId(), task.version());
        if (target.isEmpty()) return;
        long taskId = target.get(0);
        var known = new java.util.HashSet<>(db.queryForList("""
                select m.crm_kontrol_id from kontrol_listeleri l
                join kontrol_listesi_maddeleri m on m.organizasyon_id=l.organizasyon_id and m.kontrol_listesi_id=l.id
                where l.organizasyon_id=? and l.gorev_id=? and m.crm_kontrol_id is not null
                """, Long.class, organization, taskId));
        var additions = task.checks().stream().filter(check -> !known.contains(check.id())).toList();
        if (additions.isEmpty()) return;
        var lists = db.queryForList("""
                select id from kontrol_listeleri where organizasyon_id=? and gorev_id=? and liste_turu='CRM_BAKIM'
                """, Long.class, organization, taskId);
        long listId = lists.isEmpty() ? db.queryForObject("""
                insert into kontrol_listeleri (organizasyon_id,gorev_id,baslik,liste_turu,sablon_surumu)
                values (?,?,'Bakım Kontrol Listesi','CRM_BAKIM',1) returning id
                """, Long.class, organization, taskId) : lists.get(0);
        db.batchUpdate("""
                insert into kontrol_listesi_maddeleri
                    (organizasyon_id,kontrol_listesi_id,crm_kontrol_id,baslik,aciklama,zorunlu_mu,cevap_turu,sira_no)
                values (?,?,?,left(?,240),?,?,'BOOLEAN',?)
                """, additions, additions.size(), (ps, check) -> {
            ps.setLong(1, organization);
            ps.setLong(2, listId);
            ps.setLong(3, check.id());
            ps.setString(4, check.title());
            // Older CRM tasks permitted titles up to 250 characters.
            ps.setString(5, check.title().length() > 240 ? check.title() : null);
            ps.setBoolean(6, check.required());
            ps.setInt(7, check.position());
        });
    }

    public void removeAssignee(CrmAssignment task) {
        db.update("""
                update gorevler g set atanan_kullanici_id=null, crm_version=?,
                    crm_atama_id=null, kabul_eden_id=null, kabul_tarihi=null,
                    son_senkronizasyon_tarihi=current_timestamp, guncellenme_tarihi=current_timestamp
                from organizasyonlar o where g.organizasyon_id=o.id and o.crm_organizasyon_id=?
                    and g.crm_gorev_id=? and g.crm_version < ?
                """, task.version(), task.crmOrganizationId(), task.crmTaskId(), task.version());
    }

    public boolean assign(long organization, long user, CrmAssignment task,
                          OffsetDateTime scheduled, OffsetDateTime deadline) {
        int changed = db.update("""
                insert into gorevler as g (organizasyon_id, crm_gorev_id, atanan_kullanici_id,
                    crm_musteri_id, crm_asansor_id, gorev_no, baslik, gorev_turu, oncelik, aciklama,
                    crm_version, planlanan_baslangic, son_tarih, crm_atama_id, crm_durumu, son_senkronizasyon_tarihi)
                values (?,?,?,?,?,?,?,?,?,?,?,?,?,?,'atandi',current_timestamp)
                on conflict (organizasyon_id, crm_gorev_id) do update set
                    crm_atama_id=excluded.crm_atama_id,
                    kabul_eden_id=case when g.crm_atama_id=excluded.crm_atama_id
                        and g.atanan_kullanici_id=excluded.atanan_kullanici_id then g.kabul_eden_id end,
                    kabul_tarihi=case when g.crm_atama_id=excluded.crm_atama_id
                        and g.atanan_kullanici_id=excluded.atanan_kullanici_id then g.kabul_tarihi end,
                    atanan_kullanici_id=excluded.atanan_kullanici_id, crm_musteri_id=excluded.crm_musteri_id,
                    crm_asansor_id=excluded.crm_asansor_id, gorev_no=excluded.gorev_no, baslik=excluded.baslik,
                    gorev_turu=excluded.gorev_turu, oncelik=excluded.oncelik, aciklama=excluded.aciklama,
                    crm_version=excluded.crm_version, planlanan_baslangic=excluded.planlanan_baslangic,
                    son_tarih=excluded.son_tarih, son_senkronizasyon_tarihi=current_timestamp,
                    guncellenme_tarihi=current_timestamp
                where g.crm_version < excluded.crm_version
                """, organization, task.crmTaskId(), user, task.customerId(), task.elevatorId(), task.number(),
                task.title(), task.type(), task.priority(), task.description(), task.version(), scheduled, deadline,
                task.assignmentId());
        if (changed == 1) {
            var key = "assignment:" + task.crmOrganizationId() + ":" + task.crmTaskId() + ":" + task.assignmentId();
            var event = java.util.UUID.nameUUIDFromBytes(key.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            db.update("""
                    insert into bildirimler (organizasyon_id,kullanici_id,gorev_id,bildirim_turu,baslik,mesaj,olay_kimligi)
                    select organizasyon_id,atanan_kullanici_id,id,'GOREV_ATAMA','Yeni görev atandı',
                           concat(gorev_no, ' numaralı görev size atandı.'), ?
                    from gorevler where organizasyon_id=? and crm_gorev_id=? and atanan_kullanici_id=?
                    on conflict (organizasyon_id,kullanici_id,olay_kimligi) do nothing
                    """, event, organization, task.crmTaskId(), user);
            return true;
        }
        return Boolean.TRUE.equals(db.queryForObject("""
                select exists(select 1 from gorevler where organizasyon_id=? and crm_gorev_id=?
                    and atanan_kullanici_id=? and crm_version=?)
                """, Boolean.class, organization, task.crmTaskId(), user, task.version()));
    }
}
