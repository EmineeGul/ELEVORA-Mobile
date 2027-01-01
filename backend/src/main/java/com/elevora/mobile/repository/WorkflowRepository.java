package com.elevora.mobile.repository;

import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import com.elevora.mobile.dto.request.NotificationQuery;
import com.elevora.mobile.dto.request.CrmReview;
import com.elevora.mobile.dto.response.NotificationPage;
import java.util.Optional;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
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

    public void markAllRead(long org, long person) {
        sql.update("""
            update bildirimler set okundu_mu=true, okunma_tarihi=current_timestamp
            where organizasyon_id=:organization and kullanici_id=:person and not okundu_mu
            """, new Scope(org, person, 0).parameters());
    }

    public record ReadState(boolean read, OffsetDateTime readAt) {}

    public Optional<ReadState> setNotificationRead(long org, long person, long id, boolean read) {
        var params = new Scope(org, person, 0).parameters().addValue("id", id).addValue("read", read);
        return sql.query("""
            update bildirimler
            set okundu_mu=:read,
                okunma_tarihi=case when :read then coalesce(okunma_tarihi,current_timestamp) else null end
            where organizasyon_id=:organization and kullanici_id=:person and id=:id
              and not (bildirim_turu='GOREV_ATAMA' and baslik='')
            returning okundu_mu, okunma_tarihi
            """, params, (row, index) -> new ReadState(row.getBoolean(1),
                row.getObject(2, OffsetDateTime.class))).stream().findFirst();
    }

    public record Notifications(List<NotificationPage.Item> items, NotificationPage.Counts counts,
            long filteredTotal) {}

    public Notifications notifications(long org, long person, boolean admin, NotificationQuery filter, ZoneId zone) {
        var params = new Scope(org, person, 0).parameters().addValue("admin", admin)
                .addValue("offset", (long) filter.page() * filter.size()).addValue("size", filter.size());
        String match = "true";
        if (filter.search() != null && !filter.search().isBlank()) {
            var fields = "concat_ws(' ', b.baslik,b.mesaj,g.gorev_no,g.baslik,g.aciklama,g.crm_musteri_id)";
            match = "strpos(" + TaskRepository.normalize(fields) + ", " + TaskRepository.normalize(":search") + ") > 0";
            params.addValue("search", filter.search().strip());
        }
        var where = new StringBuilder(" where matches_search ");
        if (filter.category() != null) {
            where.append(switch (filter.category()) {
                case "tasks" -> " and bildirim_turu in ('GOREV_ATAMA','GOREV_DEGISIKLIK')";
                case "urgent" -> " and urgent";
                case "maintenance" -> " and bildirim_turu='BAKIM_HATIRLATMA'";
                case "approvals" -> " and bildirim_turu in ('ONAY_BEKLIYOR','ONAY_SONUCU','DUZELTME')";
                case "faults" -> " and bildirim_turu='ARIZA'";
                default -> " and false";
            });
        }
        if (filter.read() != null) {
            where.append(" and okundu_mu=:read");
            params.addValue("read", filter.read());
        }
        if (filter.priority() != null) {
            where.append(" and oncelik=:priority");
            params.addValue("priority", filter.priority());
        }
        if (filter.actionRequired() != null) {
            where.append(" and needs_action=:action");
            params.addValue("action", filter.actionRequired());
        }
        if (filter.dateFrom() != null) {
            where.append(" and olusturulma_tarihi>=:start");
            params.addValue("start", filter.dateFrom().atStartOfDay(zone).toOffsetDateTime());
        }
        if (filter.dateTo() != null) {
            where.append(" and olusturulma_tarihi<:end");
            params.addValue("end", filter.dateTo().plusDays(1).atStartOfDay(zone).toOffsetDateTime());
        }
        var query = """
            with inbox as (
                select b.*, g.id as visible_task, g.oncelik, g.crm_durumu, g.mobil_durumu, g.kabul_tarihi,
                       g.gorev_no, g.baslik as task_title, g.crm_musteri_id, g.crm_gorev_id, g.crm_asansor_id,
                       case when b.bildirim_turu='DUZELTME' and g.crm_durumu='duzeltme_bekliyor' then (
                           select a.onay_durumu from onay_islemleri a
                           where a.organizasyon_id=g.organizasyon_id and a.gorev_id=g.id
                             and a.gonderen_kullanici_id=:person
                           order by a.form_surumu desc,a.id desc limit 1
                       ) end as latest_review,
                       row_number() over (partition by b.gorev_id,b.bildirim_turu
                           order by b.olusturulma_tarihi desc,b.id desc) as occurrence,
                       pending.active, %s as matches_search
                from bildirimler b
                left join gorevler g on g.organizasyon_id=b.organizasyon_id and g.id=b.gorev_id
                    and g.atanan_kullanici_id=:person and (not :admin or g.gorev_turu in ('ariza','kontrol'))
                left join lateral (
                    select true as active from onay_islemleri a
                    join gorevler t on t.organizasyon_id=a.organizasyon_id and t.id=a.gorev_id
                    where :admin and b.bildirim_turu='ONAY_BEKLIYOR'
                      and a.organizasyon_id=b.organizasyon_id and a.gorev_id=b.gorev_id
                      and a.gonderen_kullanici_id<>:person and a.gonderen_kullanici_id=t.atanan_kullanici_id
                      and a.onay_durumu='YEREL_BEKLIYOR' and t.crm_durumu='onay_bekliyor'
                      and t.mobil_durumu='DONDURULDU'
                    limit 1
                ) pending on true
                where b.organizasyon_id=:organization and b.kullanici_id=:person
                  and not (b.bildirim_turu='GOREV_ATAMA' and b.baslik='')
            ), classified as (
                select id, bildirim_turu, okundu_mu, olusturulma_tarihi, okunma_tarihi, matches_search,
                       visible_task, gorev_no, task_title, crm_musteri_id, crm_gorev_id, crm_asansor_id,
                       oncelik, (""" + DashboardRepository.HIGH_PRIORITY + DashboardRepository.OPEN + """
                       ) as urgent,
                       case
                         when bildirim_turu='ONAY_SONUCU' then false
                         when bildirim_turu='ONAY_BEKLIYOR' and :admin
                           then occurrence=1 and coalesce(active,false)
                         when visible_task is null then null
                         when bildirim_turu='DUZELTME'
                           then occurrence=1 and crm_durumu='duzeltme_bekliyor'
                                and mobil_durumu='DONDURULDU' and latest_review in ('YEREL_IADE','CRM_IADE')
                         when crm_durumu in ('tamamlandi','kapatildi','iptal_edildi','onay_bekliyor') then false
                         when bildirim_turu in ('GOREV_ATAMA','ARIZA')
                           then occurrence=1 and kabul_tarihi is null and crm_durumu in ('acik','atandi') and mobil_durumu='TASLAK'
                       end as needs_action
                from inbox
            ), filtered as (
                select * from classified %s
            ), totals as (
                select count(*) as total, count(*) filter (where not okundu_mu) as unread,
                       coalesce(max(id) filter (where not okundu_mu),0) as latest_unread,
                       (select count(*) from filtered) as filtered_total,
                       count(*) filter (where urgent) as confirmed_urgent,
                       case when count(urgent)=count(*) then count(*) filter (where urgent) end as urgent_count,
                       case when count(needs_action)=count(*) then count(*) filter (where needs_action) end as actions
                from classified
            ), records as (
                select * from filtered order by olusturulma_tarihi desc,id desc limit :size offset :offset
            )
            select totals.*, records.*, b.baslik, b.mesaj from totals left join records on true
            left join bildirimler b on b.id=records.id and b.organizasyon_id=:organization and b.kullanici_id=:person
            order by records.olusturulma_tarihi desc,records.id desc
            """;
        return sql.query(query.formatted(match, where), params, rows -> {
            rows.next();
            long filteredTotal = rows.getLong("filtered_total");
            var counts = new NotificationPage.Counts(rows.getLong("total"), rows.getLong("unread"),
                    rows.getObject("urgent_count", Long.class), rows.getObject("actions", Long.class),
                    rows.getLong("confirmed_urgent"), rows.getLong("latest_unread"));
            var items = new ArrayList<NotificationPage.Item>();
            do {
                if (rows.getObject("id") == null) break;
                var created = rows.getObject("olusturulma_tarihi", OffsetDateTime.class);
                var read = rows.getObject("okunma_tarihi", OffsetDateTime.class);
                items.add(new NotificationPage.Item(rows.getLong("id"), rows.getString("bildirim_turu"),
                        rows.getString("baslik"), rows.getString("mesaj"), rows.getString("oncelik"),
                        NotificationPage.timestamp(created.atZoneSameInstant(zone).toOffsetDateTime()),
                        rows.getBoolean("okundu_mu"),
                        read == null ? null : NotificationPage.timestamp(read.atZoneSameInstant(zone).toOffsetDateTime()),
                        rows.getObject("visible_task", Long.class), rows.getString("gorev_no"),
                        rows.getString("task_title"), rows.getObject("crm_musteri_id", Long.class),
                        rows.getObject("urgent", Boolean.class),
                        rows.getObject("needs_action", Boolean.class), rows.getObject("crm_gorev_id", Long.class),
                        rows.getObject("crm_asansor_id", Long.class), null));
            } while (rows.next());
            return new Notifications(items, counts, filteredTotal);
        });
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
              bitis_tarihi=case when :status='onay_bekliyor' then :now
                                when :status='duzeltme_bekliyor' then null else bitis_tarihi end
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

    public boolean bindCrmSubmission(Scope s) {
        return sql.update("""
            update onay_islemleri a set onay_durumu='CRM_BEKLIYOR', crm_atama_id=g.crm_atama_id,
                mobil_olay_id=(select max(h.id) from gorev_islem_gecmisi h
                    where h.organizasyon_id=:organization and h.gorev_id=:task and h.kullanici_id=:person
                      and h.islem_turu='ONAYA_GONDERILDI')
            from gorevler g where a.organizasyon_id=:organization and a.gorev_id=:task
              and a.gonderen_kullanici_id=:person and a.onay_durumu='YEREL_BEKLIYOR'
              and g.id=a.gorev_id and g.organizasyon_id=a.organizasyon_id
              and g.atanan_kullanici_id=:person and g.kabul_eden_id=:person and g.crm_atama_id is not null
            """,s.parameters()) == 1;
    }

    public record Submitted(long id, String delivery, String key, String checksum,
            String decision, Long reviewer, Long reference, String note, String status, boolean frozen) {}

    public Optional<Submitted> submitted(Scope s, long assignment, long event, boolean lock) {
        return sql.query("""
            select a.id,a.gonderim_icerigi->'delivery',d.imza_depolama_referansi,d.imza_checksum,
                   a.onay_durumu,a.crm_degerlendiren_id,a.crm_onay_referansi,a.degerlendirme_aciklamasi,
                   g.crm_durumu,g.mobil_durumu='DONDURULDU'
            from gorevler g join onay_islemleri a on a.organizasyon_id=g.organizasyon_id and a.gorev_id=g.id
            join musteri_imzalari d on d.organizasyon_id=g.organizasyon_id and d.gorev_id=g.id
                and d.kullanici_id=a.gonderen_kullanici_id
                and d.id=cast(a.gonderim_icerigi#>>'{delivery,id}' as bigint)
                and d.kayit_surumu=cast(a.gonderim_icerigi#>>'{delivery,version}' as bigint)
                and d.durum=a.gonderim_icerigi#>>'{delivery,status}' and d.durum in ('SIGNED','UNSIGNED')
                and d.imza_checksum is not distinct from (a.gonderim_icerigi#>>'{delivery,checksum}')
                and d.rapor_surumu=cast(a.gonderim_icerigi#>>'{serviceReport,version}' as bigint)
                and d.rapor_ozeti=a.gonderim_icerigi#>>'{serviceReport,contentHash}'
            where g.organizasyon_id=:organization and g.id=:task and g.atanan_kullanici_id=:person
              and g.crm_atama_id=:assignment and a.crm_atama_id=:assignment
              and a.gonderen_kullanici_id=:person and a.mobil_olay_id=:event
              and (a.onay_durumu<>'CRM_BEKLIYOR' or d.gecersiz_zamani is null)
            """ + (lock ? " for update of g,a" : ""),
            s.parameters().addValue("assignment",assignment).addValue("event",event),
            (r,i) -> new Submitted(r.getLong(1),r.getString(2),r.getString(3),r.getString(4),
                    r.getString(5),r.getObject(6,Long.class),r.getObject(7,Long.class),r.getString(8),
                    r.getString(9),r.getBoolean(10))).stream().findFirst();
    }

    public boolean review(Scope s, CrmReview review, String outcome, OffsetDateTime now) {
        return sql.update("""
            update onay_islemleri set onay_durumu=:outcome,crm_onay_referansi=:reference,
                crm_degerlendiren_id=:reviewer,crm_degerlendiren_adi=:name,
                degerlendirme_tarihi=:now,degerlendirme_aciklamasi=:note
            where organizasyon_id=:organization and gorev_id=:task and gonderen_kullanici_id=:person
              and id=:id and onay_durumu='CRM_BEKLIYOR' and mobil_olay_id=:event
              and form_surumu=(select max(form_surumu) from onay_islemleri
                  where organizasyon_id=:organization and gorev_id=:task)
            """,s.parameters().addValue("id",review.submission()).addValue("event",review.event())
                .addValue("outcome",outcome).addValue("reference",review.reference())
                .addValue("reviewer",review.reviewer()).addValue("name",review.reviewerName())
                .addValue("note",review.note()).addValue("now",now)) == 1;
    }

    public void recordReview(Scope s, CrmReview review, String status, OffsetDateTime now) {
        String title = review.approved() ? "Görev onaylandı" : "Revizyon istendi";
        var params = s.parameters().addValue("reference",review.reference()).addValue("now",now)
                .addValue("status",status).addValue("note",review.note()).addValue("title",title)
                .addValue("type",review.approved() ? "ONAY_SONUCU" : "DUZELTME")
                .addValue("event",review.approved() ? "GOREV_ONAYLANDI" : "DUZELTME_ISTENDI")
                .addValue("message",title + (review.note()==null ? "" : " • " + review.note()))
                .addValue("key",UUID.nameUUIDFromBytes(("review:" + s.organization() + ":" + s.task()
                        + ":" + review.submission() + ":" + review.version())
                        .getBytes(java.nio.charset.StandardCharsets.UTF_8)));
        sql.update("""
            insert into gorev_islem_gecmisi(organizasyon_id,gorev_id,islem_turu,onceki_durum,yeni_durum,
                aciklama,islem_tarihi,crm_islem_referansi)
            values(:organization,:task,:event,'onay_bekliyor',:status,:note,:now,:reference)
            """,params);
        sql.update("""
            insert into bildirimler(organizasyon_id,kullanici_id,gorev_id,bildirim_turu,baslik,mesaj,olay_kimligi)
            select :organization,:person,:task,:type,:title,:message,:key
            where :type='DUZELTME' or not exists(select 1 from bildirim_tercihleri
                where organizasyon_id=:organization and kullanici_id=:person and not onay_bildirimleri)
            on conflict (organizasyon_id,kullanici_id,olay_kimligi) do nothing
            """,params);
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

    public java.util.Map<String, Boolean> categories(long org, long person) {
        return sql.queryForObject("""
            select coalesce(gorev_bildirimleri,true), coalesce(bakim_hatirlatmalari,false)
            from (select 1) seed left join bildirim_tercihleri
              on organizasyon_id=:org and kullanici_id=:person
            """, java.util.Map.of("org",org,"person",person),
            (row,i) -> java.util.Map.of("tasks",row.getBoolean(1),"maintenance",row.getBoolean(2)));
    }

    public void saveCategory(long org, long person, String category, boolean enabled) {
        boolean tasks = category.equals("tasks");
        sql.update("""
            insert into bildirim_tercihleri
                (organizasyon_id,kullanici_id,gorev_bildirimleri,bakim_hatirlatmalari,onay_bildirimleri)
            values (:org,:person,:tasks,:maintenance,true)
            on conflict (organizasyon_id,kullanici_id) do update set
              gorev_bildirimleri=case when :isTask then excluded.gorev_bildirimleri else bildirim_tercihleri.gorev_bildirimleri end,
              bakim_hatirlatmalari=case when :isTask then bildirim_tercihleri.bakim_hatirlatmalari else excluded.bakim_hatirlatmalari end,
              guncellenme_tarihi=current_timestamp
            """, java.util.Map.of("org",org,"person",person,"isTask",tasks,
                    "tasks",!tasks || enabled,"maintenance",!tasks && enabled));
    }

    public boolean approvalNotifications(long organization, long person) {
        return Boolean.TRUE.equals(sql.queryForObject("""
            select not exists (select 1 from bildirim_tercihleri
                where organizasyon_id=:organization and kullanici_id=:person and not onay_bildirimleri)
            """, java.util.Map.of("organization", organization, "person", person), Boolean.class));
    }

    public void saveApprovalNotifications(long organization, long person, boolean enabled) {
        sql.update("""
            insert into bildirim_tercihleri (organizasyon_id,kullanici_id,onay_bildirimleri,gorev_bildirimleri)
            values (:organization,:person,:enabled,true)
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
