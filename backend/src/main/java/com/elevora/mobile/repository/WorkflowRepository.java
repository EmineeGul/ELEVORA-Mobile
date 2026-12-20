package com.elevora.mobile.repository;

import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
@Profile("!bootstrap")
public class WorkflowRepository {
    private final NamedParameterJdbcTemplate sql;

    public WorkflowRepository(NamedParameterJdbcTemplate sql) {
        this.sql = sql;
    }

    public record Pending(long id, long task, long sender, OffsetDateTime submitted, String content) {}

    public List<Pending> pending(long org, long reviewer, Long approval) {
        return sql.query("""
            select a.id, a.gorev_id, a.gonderen_kullanici_id, a.gonderilme_tarihi, a.gonderim_icerigi
            from onay_islemleri a join gorevler g on g.organizasyon_id=a.organizasyon_id and g.id=a.gorev_id
            where a.organizasyon_id=:organization and a.gonderen_kullanici_id<>:person
              and a.gonderen_kullanici_id=g.atanan_kullanici_id and a.onay_durumu='YEREL_BEKLIYOR'
              and g.crm_durumu='onay_bekliyor' and g.mobil_durumu='DONDURULDU'
            """ + (approval == null ? " order by a.id" : " and a.id=:approval for update of g,a"),
            new Scope(org, reviewer, 0).parameters().addValue("approval", approval),
            (r,i) -> new Pending(r.getLong(1),r.getLong(2),r.getLong(3),r.getObject(4,OffsetDateTime.class),r.getString(5)));
    }

    public void time(Scope s, long elapsed, OffsetDateTime since, OffsetDateTime now) {
        sql.update("""
            update gorevler set birikmis_sure_ms=:elapsed, aktif_baslangic=:since, guncellenme_tarihi=:now
            where organizasyon_id=:organization and id=:task and atanan_kullanici_id=:person
            """, s.parameters().addValue("elapsed",elapsed).addValue("since",since).addValue("now",now));
    }

    public void state(Scope s, String status, String mobile, OffsetDateTime now) {
        sql.update("""
            update gorevler set crm_durumu=:status, mobil_durumu=:mobile, guncellenme_tarihi=:now,
              bitis_tarihi=case when :status='onay_bekliyor' then :now else bitis_tarihi end
            where organizasyon_id=:organization and id=:task
            """, s.parameters().addValue("status",status).addValue("mobile",mobile).addValue("now",now));
    }

    public Integer freeze(Scope s, boolean maintenance, boolean freeze, long version) {
        String table = maintenance ? "bakim_formlari" : "ariza_mudahale_formlari";
        return sql.query("""
            update %1$s set form_durumu=:next,
                mobil_taslak=jsonb_set(mobil_taslak,'{version}',to_jsonb(taslak_kilit_surumu+1)),
                taslak_kilit_surumu=taslak_kilit_surumu+1
            where organizasyon_id=:organization and gorev_id=:task and kullanici_id=:person
              and form_durumu=:previous and (:version=-1 or taslak_kilit_surumu=:version)
              and form_surumu=(select max(form_surumu) from %1$s where organizasyon_id=:organization and gorev_id=:task)
            returning form_surumu
            """.formatted(table), s.parameters().addValue("next",freeze?"DONDURULDU":"TASLAK")
                .addValue("previous",freeze?"TASLAK":"DONDURULDU").addValue("version",version),
                (r,i) -> r.getInt(1)).stream().findFirst().orElse(null);
    }

    public boolean submit(Scope s, boolean maintenance, int form, String content, OffsetDateTime now) {
        return sql.update("""
            insert into onay_islemleri (organizasyon_id,gorev_id,gonderen_kullanici_id,form_surumu,
                bakim_form_surumu,ariza_form_surumu,gonderim_icerigi,gonderilme_tarihi)
            select :organization,:task,:person,
                greatest(:form,coalesce(max(form_surumu),0)+1),:maintenance,:fault,cast(:content as jsonb),:now
            from onay_islemleri where organizasyon_id=:organization and gorev_id=:task
            having count(*) filter(where onay_durumu in ('YEREL_BEKLIYOR','CRM_BEKLIYOR'))=0
            """, s.parameters().addValue("form",form).addValue("maintenance",maintenance?form:null)
                .addValue("fault",maintenance?null:form).addValue("content",content).addValue("now",now)) == 1;
    }

    public boolean decide(Scope reviewer, long approval, String outcome, String note, OffsetDateTime now) {
        return sql.update("""
            update onay_islemleri set onay_durumu=:outcome,degerlendiren_kullanici_id=:person,
                degerlendirme_tarihi=:now,degerlendirme_aciklamasi=:note
            where organizasyon_id=:organization and gorev_id=:task and id=:approval
                and gonderen_kullanici_id<>:person and onay_durumu='YEREL_BEKLIYOR'
            """, reviewer.parameters().addValue("approval",approval).addValue("outcome",outcome)
                .addValue("note",note).addValue("now",now)) == 1;
    }

    public void history(Scope s, String event, String from, String to, String note, OffsetDateTime now) {
        sql.update("""
            insert into gorev_islem_gecmisi (organizasyon_id,gorev_id,kullanici_id,islem_turu,
                onceki_durum,yeni_durum,aciklama,islem_tarihi)
            values (:organization,:task,:person,:event,:previous,:next,:note,:now)
            """, s.parameters().addValue("event",event).addValue("previous",from).addValue("next",to)
                .addValue("note",note).addValue("now",now));
    }

    public boolean approvalNotifications(long organization, long person) {
        return Boolean.TRUE.equals(sql.queryForObject("""
            select not exists (select 1 from bildirim_tercihleri
                where organizasyon_id=:organization and kullanici_id=:person and not onay_bildirimleri)
            """, java.util.Map.of("organization", organization, "person", person), Boolean.class));
    }

    public void saveApprovalNotifications(long organization, long person, boolean enabled) {
        sql.update("""
            insert into bildirim_tercihleri (organizasyon_id,kullanici_id,onay_bildirimleri)
            values (:organization,:person,:enabled)
            on conflict (organizasyon_id,kullanici_id) do update
            set onay_bildirimleri=excluded.onay_bildirimleri, guncellenme_tarihi=current_timestamp
            """, java.util.Map.of("organization", organization, "person", person, "enabled", enabled));
    }

    public void notifyUsers(Scope s, Long recipient, String type, String title) {
        sql.update("""
            insert into bildirimler (organizasyon_id,kullanici_id,gorev_id,bildirim_turu,baslik,mesaj,olay_kimligi)
            select u.organizasyon_id,u.id,:task,:type,:title,concat('Görev #',:task,' • ',cast(:title as text)),:event
            from kullanicilar u join kullanici_rolleri k on k.organizasyon_id=u.organizasyon_id and k.kullanici_id=u.id
            join roller r on r.id=k.rol_id where u.organizasyon_id=:organization and u.id<>:person
            and (:type <> 'ONAY_SONUCU' or not exists (
                select 1 from bildirim_tercihleri p where p.organizasyon_id=u.organizasyon_id
                and p.kullanici_id=u.id and not p.onay_bildirimleri))
            """ + (recipient == null ? " and u.aktif_mi and u.mobil_erisim_aktif_mi and r.rol_kodu='COMPANY_ADMIN'"
                : " and u.id=:recipient"), s.parameters().addValue("recipient",recipient).addValue("type",type)
                .addValue("title",title).addValue("event",UUID.randomUUID()));
    }
}
