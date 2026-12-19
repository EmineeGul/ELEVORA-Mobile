package com.elevora.mobile.repository;

import com.elevora.mobile.dto.request.TaskQuery;
import com.elevora.mobile.dto.response.TaskPage.Counts;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
@Profile("!bootstrap")
public class TaskRepository {
    private static final String ASSIGNED = DashboardRepository.ASSIGNED;
    private static final String SEARCH_TEXT = """
        concat_ws(' ', gorev_no, baslik, aciklama, crm_musteri_id, crm_asansor_id)
        """;
    private static final String PRIORITY_ORDER = """
        order by case when crm_durumu in ('tamamlandi','kapatildi','iptal_edildi') then 4
                      when oncelik = 'kritik' then 0 when oncelik = 'yuksek' then 1
                      when oncelik = 'orta' then 2 else 3 end,
                 planlanan_baslangic nulls last, id
        """;
    private static final String DETAILS = """
        select g.*, coalesce(c.total, 0) as item_count, coalesce(c.answered, 0) as answered,
               a.onay_durumu as approval,
               case when g.task_status = 'duzeltme_bekliyor' and a.onay_durumu in ('CRM_IADE','YEREL_IADE')
                    then a.degerlendirme_aciklamasi end as correction
        from (%s) g
        left join lateral (
            select count(distinct m.id) as total,
                   count(distinct m.id) filter (where case
                       when r.bakim_ayrintilari ->> 'result' in ('SUITABLE', 'NONCONFORMING') then true
                       when r.bakim_ayrintilari ->> 'result' = 'NOT_APPLICABLE' then m.uygulanamaz_izinli
                           and (not m.zorunlu_mu or r.aciklama ~ '[^[:space:]]')
                       else case m.cevap_turu
                           when 'BOOLEAN' then jsonb_typeof(r.cevap) = 'boolean'
                           when 'SAYI' then jsonb_typeof(r.cevap) = 'number'
                           when 'METIN' then jsonb_typeof(r.cevap) = 'string'
                               and btrim(r.cevap #>> '{}') <> ''
                           else false end
                       end) as answered
            from kontrol_listeleri l
            join kontrol_listesi_maddeleri m on m.organizasyon_id = l.organizasyon_id
                and m.kontrol_listesi_id = l.id
            left join kontrol_listesi_cevaplari r on r.organizasyon_id = m.organizasyon_id
                and r.kontrol_maddesi_id = m.id
            where l.organizasyon_id = g.organizasyon_id and l.gorev_id = g.id
                and g.gorev_turu = 'bakim' and g.task_status in (%s)
        ) c on true
        left join lateral (
            select onay_durumu, degerlendirme_aciklamasi from onay_islemleri
            where organizasyon_id = g.organizasyon_id and gorev_id = g.id
              and gonderen_kullanici_id = :person
            order by form_surumu desc limit 1
        ) a on true
        %s
        """;
    public record Criteria(long organization, long person, String search, TaskQuery query, Instant from,
                           Instant until, int page, int size, boolean faultOperationsOnly) {}
    public record Row(long id, String number, String title, String type, String status, String priority,
                      Long customerId, Long elevatorId, String description, Instant scheduled, Instant deadline,
                      Instant completedAt, long itemCount, long answered, String approval) {}
    public record Result(List<Row> records, long total, Counts counts) {}

    private final NamedParameterJdbcTemplate sql;

    public TaskRepository(NamedParameterJdbcTemplate sql) {
        this.sql = sql;
    }

    public Result list(Criteria criteria) {
        var params = tenant(criteria.organization(), criteria.person());
        var query = criteria.query();
        var where = new StringBuilder(ASSIGNED);
        if (criteria.faultOperationsOnly()) where.append(" and gorev_turu in ('ariza','kontrol') ");
        if (!criteria.search().isEmpty()) {
            where.append(" and strpos(").append(normalize(SEARCH_TEXT)).append(", ")
                    .append(normalize(":search")).append(") > 0 ");
            params.addValue("search", criteria.search());
        }
        filter(where, params, "gorev_turu", "type", query.type());
        filter(where, params, "oncelik", "priority", query.priority());
        filter(where, params, "crm_musteri_id", "customer", query.customerId());
        if (criteria.from() != null) {
            where.append(" and planlanan_baslangic >= :from and planlanan_baslangic < :until ");
            params.addValue("from", criteria.from().atOffset(java.time.ZoneOffset.UTC));
            params.addValue("until", criteria.until().atOffset(java.time.ZoneOffset.UTC));
        }
        if (Boolean.TRUE.equals(query.urgent())) {
            where.append(DashboardRepository.OPEN).append(DashboardRepository.URGENT);
        }
        if (Boolean.TRUE.equals(query.dashboardToday())) {
            where.append(" and crm_durumu <> 'iptal_edildi' ");
        }

        Counts counts = sql.queryForObject("""
            select count(*) as total,
                   count(*) filter (where task_status in (%s)) as pending,
                   count(*) filter (where task_status in (%s)) as progress,
                   count(*) filter (where crm_durumu = 'onay_bekliyor') as approval,
                   count(*) filter (where crm_durumu in (%s)) as completed
            """.formatted(DashboardRepository.PENDING_STATUSES, DashboardRepository.PROGRESS_STATUSES,
                          DashboardRepository.COMPLETED_STATUSES) + where, params,
            (rs, index) -> new Counts(rs.getLong("total"), rs.getLong("pending"), rs.getLong("progress"),
                    rs.getLong("approval"), rs.getLong("completed")));

        if (query.status() != null) {
            where.append(" and task_status in (").append(statuses(query.status())).append(") ");
        }

        long total = query.status() == null ? counts.all()
                : sql.queryForObject("select count(*) " + where, params, Long.class);
        var order = query.sort() == TaskQuery.Sort.scheduled ? DashboardRepository.BY_SCHEDULE : PRIORITY_ORDER;
        params.addValue("limit", criteria.size()).addValue("offset", (long) criteria.page() * criteria.size());
        var page = "select *, left(aciklama, 500) as summary " + where + order + " limit :limit offset :offset";
        return new Result(sql.query(DETAILS.formatted(page, DashboardRepository.PROGRESS_STATUSES, order),
                params, ROW), total, counts);
    }

    public List<Long> customers(long organization, long person, String search) {
        return sql.queryForList("select distinct crm_musteri_id " + ASSIGNED
                + " and crm_musteri_id is not null and strpos(cast(crm_musteri_id as text), :search) > 0 "
                + " order by crm_musteri_id limit 50", tenant(organization, person).addValue("search", search), Long.class);
    }

    private static MapSqlParameterSource tenant(long organization, long person) {
        return new MapSqlParameterSource("organization", organization).addValue("person", person);
    }

    private static void filter(StringBuilder where, MapSqlParameterSource params, String column,
                               String name, Object value) {
        if (value != null) {
            where.append(" and ").append(column).append(" = :").append(name);
            params.addValue(name, value);
        }
    }

    static String normalize(String expression) {
        // NFC composes Turkish base letters and marks before ASCII case folding.
        return "lower(translate(replace(normalize(" + expression + ", NFC), 'i\u0307', 'i'), "
                + "'İIıÇçĞğÖöŞşÜü', 'iiiccggoossuu') collate \"C\")";
    }

    private static String statuses(TaskQuery.Status status) {
        return switch (status) {
            case pending -> DashboardRepository.PENDING_STATUSES;
            case dashboardPending -> DashboardRepository.DASHBOARD_PENDING_STATUSES;
            case inProgress -> DashboardRepository.PROGRESS_STATUSES;
            case approval -> "'onay_bekliyor'";
            case completed -> DashboardRepository.COMPLETED_STATUSES;
            case correction -> "'duzeltme_bekliyor'";
            case cancelled -> "'iptal_edildi'";
        };
    }

    private static Instant instant(java.sql.ResultSet rs, String column) throws java.sql.SQLException {
        var value = rs.getObject(column, OffsetDateTime.class);
        return value == null ? null : value.toInstant();
    }

    private static final RowMapper<Row> ROW = (rs, index) -> new Row(rs.getLong("id"),
            rs.getString("gorev_no"), rs.getString("baslik"), rs.getString("gorev_turu"),
            rs.getString("task_status"), rs.getString("oncelik"), rs.getObject("crm_musteri_id", Long.class),
            rs.getObject("crm_asansor_id", Long.class), rs.getString("summary"), instant(rs, "planlanan_baslangic"),
            instant(rs, "son_tarih"), instant(rs, "bitis_tarihi"), rs.getLong("item_count"), rs.getLong("answered"),
            rs.getString("approval"));

    public record DetailRow(Row task, String technician, String workStatus, Instant createdAt,
                            Instant startedAt, String correction, Long accumulated, Instant activeSince) {
        public DetailRow(Row task, String technician, String workStatus, Instant createdAt,
                         Instant startedAt, String correction) {
            this(task, technician, workStatus, createdAt, startedAt, correction, null, null);
        }
    }

    public record HistoryRow(long id, String operation, String actor, Instant occurredAt,
                             String fromStatus, String toStatus, String description) {}
    public record PhotoRow(long id, String name, String mimeType, long bytes) {}

    public java.util.Optional<DetailRow> detail(long organization, long person, long taskId) {
        var query = """
            select gorevler.*, task_status, aciklama as summary,
                   (select concat_ws(' ', u.ad, u.soyad) from kullanicilar u
                    where u.organizasyon_id = gorevler.organizasyon_id
                      and u.id = gorevler.atanan_kullanici_id) as technician
            """ + ASSIGNED + " and id = :id";
        return sql.query(DETAILS.formatted(query, DashboardRepository.PROGRESS_STATUSES, ""),
            tenant(organization, person).addValue("id", taskId),
            (rs, index) -> new DetailRow(ROW.mapRow(rs, index), rs.getString("technician"),
                    rs.getString("mobil_durumu"), instant(rs, "olusturulma_tarihi"), instant(rs, "baslama_tarihi"),
                    rs.getString("correction"), rs.getObject("birikmis_sure_ms", Long.class), instant(rs, "aktif_baslangic"))).stream().findFirst();
    }

    public List<String> checklistTitles(long organization, long taskId) {
        return sql.queryForList("""
            select m.baslik from kontrol_listeleri l
            join kontrol_listesi_maddeleri m on m.organizasyon_id = l.organizasyon_id
                and m.kontrol_listesi_id = l.id
            where l.organizasyon_id = :organization and l.gorev_id = :id
            order by l.id, m.sira_no, m.id limit 100
            """, new MapSqlParameterSource("organization", organization).addValue("id", taskId), String.class);
    }

    public List<PhotoRow> photos(long organization, long person, long taskId) {
        return sql.query("""
            select id, dosya_adi, mime_type, dosya_boyutu from saha_fotograflari
            where silinme is null and organizasyon_id = :organization and kullanici_id = :person and gorev_id = :id
            order by yuklenme_tarihi desc, id desc limit 50
            """, tenant(organization, person).addValue("id", taskId),
            (rs, index) -> new PhotoRow(rs.getLong("id"), rs.getString("dosya_adi"),
                    rs.getString("mime_type"), rs.getLong("dosya_boyutu")));
    }

    public List<HistoryRow> history(long organization, long taskId, long offset, int limit) {
        return sql.query("""
            select h.*, concat_ws(' ', u.ad, u.soyad) as actor from gorev_islem_gecmisi h
            left join kullanicilar u on u.organizasyon_id = h.organizasyon_id and u.id = h.kullanici_id
            join gorevler g on g.organizasyon_id=h.organizasyon_id and g.id=h.gorev_id
            where h.organizasyon_id = :organization and h.gorev_id = :id
              and (h.kullanici_id=g.atanan_kullanici_id or h.kullanici_id is null
                or not exists (select from onay_islemleri a where a.organizasyon_id=h.organizasyon_id
                    and a.gorev_id=h.gorev_id and a.gonderen_kullanici_id<>g.atanan_kullanici_id)
                or exists (select from onay_islemleri a where a.organizasyon_id=h.organizasyon_id
                    and a.gorev_id=h.gorev_id and a.gonderen_kullanici_id=g.atanan_kullanici_id
                    and a.degerlendirme_tarihi=h.islem_tarihi and a.degerlendiren_kullanici_id=h.kullanici_id))
            order by h.islem_tarihi desc, h.id desc limit :limit offset :offset
            """, new MapSqlParameterSource("organization", organization).addValue("id", taskId)
                    .addValue("limit", limit).addValue("offset", offset),
            (rs, index) -> new HistoryRow(rs.getLong("id"), rs.getString("islem_turu"),
                    rs.getString("actor"), instant(rs, "islem_tarihi"), rs.getString("onceki_durum"),
                    rs.getString("yeni_durum"), rs.getString("aciklama")));
    }

    public boolean lockAssignedTask(long organization, long person, long taskId) {
        return !sql.queryForList("""
            select id from gorevler where organizasyon_id = :organization
                and atanan_kullanici_id = :person and id = :id for update
            """, tenant(organization, person).addValue("id", taskId), Long.class).isEmpty();
    }

    public boolean recordStart(long organization, long person, long taskId, String previousStatus, Instant now) {
        var params = tenant(organization, person).addValue("id", taskId)
                .addValue("previous", previousStatus).addValue("now", now.atOffset(java.time.ZoneOffset.UTC));
        int updated = sql.update("""
            update gorevler set mobil_durumu = 'CALISILIYOR', baslama_tarihi = :now,
                aktif_baslangic = :now, birikmis_sure_ms = 0, guncellenme_tarihi = :now
            where organizasyon_id = :organization and atanan_kullanici_id = :person and id = :id
                and crm_durumu = :previous and mobil_durumu = 'TASLAK' and baslama_tarihi is null
            """, params);
        if (updated != 1) return false;
        sql.update("""
            insert into gorev_islem_gecmisi (organizasyon_id, gorev_id, kullanici_id, islem_turu,
                    onceki_durum, yeni_durum, islem_tarihi)
            values (:organization, :id, :person, 'GOREV_BASLATILDI', :previous, 'devam_ediyor', :now)
            """, params);
        return true;
    }
}
