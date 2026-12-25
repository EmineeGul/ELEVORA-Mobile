package com.elevora.mobile.repository;

import com.elevora.mobile.dto.request.TaskQuery;
import com.elevora.mobile.dto.response.CustomerDetail;
import com.elevora.mobile.dto.response.TaskPage.Counts;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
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
    private static final String SCHEDULE_RANGE = " and planlanan_baslangic >= :from and planlanan_baslangic < :until ";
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
    public record CalendarRow(long id, String number, String type, String status, String priority,
                              Instant scheduled, Instant deadline, Long customerId, Long elevatorId, Long crmTaskId, String title) {}

    private final NamedParameterJdbcTemplate sql;

    public TaskRepository(NamedParameterJdbcTemplate sql) {
        this.sql = sql;
    }

    public List<CalendarRow> calendar(long organization, long person, Instant from, Instant until) {
        var params = tenant(organization, person)
                .addValue("from", from.atOffset(java.time.ZoneOffset.UTC))
                .addValue("until", until.atOffset(java.time.ZoneOffset.UTC));
        return sql.query("""
                select id, gorev_no, gorev_turu, task_status, oncelik, planlanan_baslangic, son_tarih,
                       crm_musteri_id, crm_asansor_id, crm_gorev_id, baslik
                """ + ASSIGNED + SCHEDULE_RANGE + DashboardRepository.BY_SCHEDULE, params,
                (rs, index) -> new CalendarRow(rs.getLong("id"), rs.getString("gorev_no"),
                        rs.getString("gorev_turu"), rs.getString("task_status"), rs.getString("oncelik"),
                        instant(rs, "planlanan_baslangic"), instant(rs, "son_tarih"),
                        rs.getObject("crm_musteri_id", Long.class), rs.getObject("crm_asansor_id", Long.class),
                        rs.getObject("crm_gorev_id", Long.class), rs.getString("baslik")));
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
            boolean summary = query.range() == TaskQuery.DateRange.dashboardSummary;
            boolean today = query.range() == TaskQuery.DateRange.today && Boolean.TRUE.equals(query.dashboardToday());
            if (summary || today) {
                where.append(summary ? DashboardRepository.DAILY_SCOPE : DashboardRepository.TODAY);
                params.addValue("start", criteria.from().atOffset(java.time.ZoneOffset.UTC));
                params.addValue("end", criteria.until().atOffset(java.time.ZoneOffset.UTC));
            } else {
                where.append(SCHEDULE_RANGE);
                params.addValue("from", criteria.from().atOffset(java.time.ZoneOffset.UTC));
                params.addValue("until", criteria.until().atOffset(java.time.ZoneOffset.UTC));
            }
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

    public record CustomerRow(long customerId, Long elevatorCount, long activeTaskCount, long openFaultCount,
                              Instant nextMaintenanceAt, Instant lastCompletedAt, Long totalElevatorCount) {}

    public List<CustomerRow> customerSummaries(long organization, long person, Instant now) {
        var params = tenant(organization, person).addValue("now", now.atOffset(java.time.ZoneOffset.UTC));
        var query = """
            with assigned as (
                select crm_musteri_id, crm_asansor_id, gorev_turu, planlanan_baslangic, bitis_tarihi,
                       crm_durumu, (true %s) as active, (%s) as unfinished
                %s and crm_musteri_id is not null
            )
            select crm_musteri_id,
                   (select nullif(count(distinct crm_asansor_id), 0) from assigned) as total_elevators,
                   nullif(count(distinct crm_asansor_id), 0) as elevator_count,
                   count(*) filter (where active) as active_tasks,
                   count(*) filter (where active and gorev_turu = 'ariza') as open_faults,
                   min(planlanan_baslangic) filter (where active and unfinished
                       and gorev_turu = 'bakim' and planlanan_baslangic > :now) as next_maintenance,
                   max(bitis_tarihi) filter (where crm_durumu in (%s)) as last_completed
            from assigned
            group by crm_musteri_id
            order by crm_musteri_id
            """.formatted(DashboardRepository.OPEN, DashboardRepository.UNFINISHED,
                          ASSIGNED, DashboardRepository.COMPLETED_STATUSES);
        return sql.query(query, params, (rs, index) -> new CustomerRow(
                rs.getLong("crm_musteri_id"), rs.getObject("elevator_count", Long.class),
                rs.getLong("active_tasks"), rs.getLong("open_faults"),
                instant(rs, "next_maintenance"), instant(rs, "last_completed"),
                rs.getObject("total_elevators", Long.class)));
    }

    public record ElevatorTaskRow(long elevatorId, long id, String number, String type, String status,
                                  String priority, Instant scheduled, boolean upcomingMaintenance) {}

    public List<ElevatorTaskRow> elevatorTasks(long organization, long person, long customerId, Instant now) {
        var params = tenant(organization, person).addValue("customer", customerId)
                .addValue("now", now.atOffset(java.time.ZoneOffset.UTC));
        var query = DashboardRepository.TASK
                + ", (gorev_turu = 'bakim' and planlanan_baslangic > :now and "
                + DashboardRepository.UNFINISHED + ") is true as upcoming "
                + ASSIGNED + DashboardRepository.OPEN
                + " and crm_musteri_id = :customer and crm_asansor_id is not null "
                + DashboardRepository.BY_SCHEDULE;
        return sql.query(query, params, (rs, index) -> new ElevatorTaskRow(
                rs.getLong("elevatorId"), rs.getLong("id"), rs.getString("number"), rs.getString("type"),
                rs.getString("status"), rs.getString("priority"), instant(rs, "scheduled"), rs.getBoolean("upcoming")));
    }

    private static final String CUSTOMER_TASKS = """
            with scoped as (
                select id, organizasyon_id, crm_asansor_id, gorev_no, gorev_turu, crm_durumu, bitis_tarihi
            """ + ASSIGNED + """
                and crm_musteri_id = :customer and crm_asansor_id is not null
                and gorev_turu in ('bakim','ariza','kontrol')
            )
            """;

    private static LocalDateTime archiveTime(java.sql.ResultSet rs, String column, ZoneId zone)
            throws java.sql.SQLException {
        var time = instant(rs, column);
        return time == null ? null : LocalDateTime.ofInstant(time, zone);
    }

    public Map<Long, CustomerDetail.Archive> customerArchives(long organization, long person,
                                                              long customerId, ZoneId zone) {
        var params = tenant(organization, person).addValue("customer", customerId);
        var archives = new HashMap<Long, CustomerDetail.Archive>();
        java.util.function.LongFunction<CustomerDetail.Archive> archive = id -> archives.computeIfAbsent(id,
                key -> new CustomerDetail.Archive(new ArrayList<>(), new ArrayList<>(), new ArrayList<>(), new ArrayList<>()));
        sql.query(CUSTOMER_TASKS + """
                select g.*, a.assessment from scoped g
                left join lateral (
                    select gonderim_icerigi->>'assessment' as assessment from onay_islemleri
                    where organizasyon_id=g.organizasyon_id and gorev_id=g.id and gonderen_kullanici_id=:person
                      and onay_durumu in ('CRM_ONAY','YEREL_ONAY')
                    order by form_surumu desc limit 1
                ) a on true
                where g.crm_durumu in (%s)
                order by g.bitis_tarihi desc nulls last, g.id desc
                """.formatted(DashboardRepository.COMPLETED_STATUSES), params, rs -> {
            archive.apply(rs.getLong("crm_asansor_id")).operations().add(new CustomerDetail.Operation(
                    rs.getLong("id"), rs.getString("gorev_no"), rs.getString("gorev_turu"),
                    archiveTime(rs, "bitis_tarihi", zone), rs.getString("assessment")));
        });
        sql.query(CUSTOMER_TASKS + """
                select g.crm_asansor_id,g.id,g.gorev_no,u.malzeme_adi,u.miktar,u.birim,
                       (select min(h.tarih) from malzeme_gecmisi h
                        where h.organizasyon_id=u.organizasyon_id and h.gorev_id=u.gorev_id
                          and h.kullanici_id=:person and h.kayit_id=u.id and h.istek->>'kind'='PART') as recorded,
                       p.ayrinti->>'oldSerial' as old_serial,
                       array(select jsonb_array_elements_text(case when jsonb_typeof(p.ayrinti->'serials')='array'
                           then p.ayrinti->'serials' else '[]'::jsonb end)) as serials
                from scoped g join kullanilan_malzemeler u on u.organizasyon_id=g.organizasyon_id
                    and u.gorev_id=g.id and u.kullanici_id=:person and u.silinme is null
                join parca_degisimleri p on p.organizasyon_id=u.organizasyon_id and p.gorev_id=u.gorev_id
                    and p.kullanim_id=u.id and p.silinme is null
                where g.crm_durumu in (%s)
                order by recorded desc nulls last,u.id desc
                """.formatted(DashboardRepository.COMPLETED_STATUSES), params, rs -> {
            archive.apply(rs.getLong("crm_asansor_id")).parts().add(new CustomerDetail.Part(
                    rs.getLong("id"), rs.getString("gorev_no"), rs.getString("malzeme_adi"),
                    rs.getString("miktar"), rs.getString("birim"), archiveTime(rs, "recorded", zone),
                    rs.getString("old_serial"), List.of((String[]) rs.getArray("serials").getArray())));
        });
        sql.query(CUSTOMER_TASKS + """
                select g.crm_asansor_id,g.id,a.id as submission,a.onay_durumu,
                       a.gonderim_icerigi#>>'{serviceReport,number}' as report_no,
                       cast(a.gonderim_icerigi#>>'{serviceReport,savedAt}' as timestamptz) as saved
                from scoped g join onay_islemleri a on a.organizasyon_id=g.organizasyon_id
                    and a.gorev_id=g.id and a.gonderen_kullanici_id=:person
                where a.gonderim_icerigi#>>'{task,id}' = cast(g.id as text)
                  and a.gonderim_icerigi#>>'{serviceReport,number}' is not null
                  and a.gonderim_icerigi#>>'{serviceReport,version}' ~ '^[1-9][0-9]*$'
                order by saved desc nulls last,a.id desc
                """, params, rs -> {
            archive.apply(rs.getLong("crm_asansor_id")).reports().add(new CustomerDetail.Report(
                    rs.getLong("id"), rs.getLong("submission"), rs.getString("report_no"),
                    archiveTime(rs, "saved", zone), rs.getString("onay_durumu")));
        });
        sql.query(CUSTOMER_TASKS + """
                select g.crm_asansor_id,g.id,f.dosya_id,f.dosya_adi,f.mime_type,f.yuklenme_tarihi
                from scoped g join gorev_dosyalari f on f.organizasyon_id=g.organizasyon_id
                    and f.gorev_id=g.id and f.kullanici_id=:person and f.silinme is null
                where f.dosya_id is not null and f.depolama_referansi=cast(f.dosya_id as text)
                  and (f.mime_type='application/pdf' or f.mime_type like 'image/%')
                  and ((g.gorev_turu='bakim' and exists (select 1 from bakim_formlari b
                       where b.organizasyon_id=g.organizasyon_id and b.gorev_id=g.id))
                    or (g.gorev_turu in ('ariza','kontrol') and exists (select 1 from ariza_mudahale_formlari m
                       where m.organizasyon_id=g.organizasyon_id and m.gorev_id=g.id)))
                order by f.yuklenme_tarihi desc,f.dosya_id
                """, params, rs -> {
            archive.apply(rs.getLong("crm_asansor_id")).files().add(new CustomerDetail.File(
                    rs.getLong("id"), rs.getString("dosya_id"), rs.getString("dosya_adi"),
                    rs.getString("mime_type"), archiveTime(rs, "yuklenme_tarihi", zone)));
        });
        return archives;
    }

    public record CustomerDetailRow(Long elevatorId, Long elevatorCount, long activeTasks, long openFaults,
                                    Instant lastCompleted, Instant lastMaintenance, Instant nextMaintenance,
                                    List<Long> taskIds) {}

    public List<CustomerDetailRow> customerDetail(long organization, long person, long customerId, Instant now) {
        var params = tenant(organization, person).addValue("customer", customerId)
                .addValue("now", now.atOffset(java.time.ZoneOffset.UTC));
        var query = """
            with assigned as (
                select id, crm_musteri_id, crm_asansor_id, gorev_turu, planlanan_baslangic, bitis_tarihi,
                       (true %s) as active, (%s) as unfinished, crm_durumu in (%s) as completed
                %s and crm_musteri_id = :customer
            )
            select crm_asansor_id, nullif(count(distinct crm_asansor_id), 0) as elevator_count,
                   count(*) filter (where active) as active_tasks,
                   count(*) filter (where active and gorev_turu = 'ariza') as open_faults,
                   max(bitis_tarihi) filter (where completed) as last_completed,
                   max(bitis_tarihi) filter (where completed and gorev_turu = 'bakim') as last_maintenance,
                   min(planlanan_baslangic) filter (where active and unfinished
                       and gorev_turu = 'bakim' and planlanan_baslangic > :now) as next_maintenance,
                   array_agg(cast(id as bigint) order by id) as task_ids
            from assigned
            group by grouping sets ((crm_musteri_id), (crm_musteri_id, crm_asansor_id))
            having grouping(crm_asansor_id) = 1 or crm_asansor_id is not null
            order by crm_asansor_id nulls first
            """.formatted(DashboardRepository.OPEN, DashboardRepository.UNFINISHED,
                          DashboardRepository.COMPLETED_STATUSES, ASSIGNED);
        return sql.query(query, params, (rs, index) -> new CustomerDetailRow(
                rs.getObject("crm_asansor_id", Long.class), rs.getObject("elevator_count", Long.class),
                rs.getLong("active_tasks"), rs.getLong("open_faults"), instant(rs, "last_completed"),
                instant(rs, "last_maintenance"), instant(rs, "next_maintenance"),
                List.of((Long[]) rs.getArray("task_ids").getArray())));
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
                            Instant startedAt, String correction, Long accumulated, Instant activeSince,
                            Long assignmentVersion, Instant acceptedAt, Long crmTaskId, Long maintenancePlanId) {
        public DetailRow(Row task, String technician, String workStatus, Instant createdAt,
                         Instant startedAt, String correction, Long accumulated, Instant activeSince,
                         Long assignmentVersion, Instant acceptedAt) {
            this(task, technician, workStatus, createdAt, startedAt, correction, accumulated, activeSince,
                    assignmentVersion, acceptedAt, null, null);
        }
        public DetailRow(Row task, String technician, String workStatus, Instant createdAt,
                         Instant startedAt, String correction, Long accumulated, Instant activeSince) {
            this(task, technician, workStatus, createdAt, startedAt, correction, accumulated, activeSince, null, null);
        }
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
                   case when exists (select 1 from kullanicilar u where u.organizasyon_id=gorevler.organizasyon_id
                       and u.id=gorevler.atanan_kullanici_id and u.crm_kullanici_id is not null
                       and u.parola_hash is null) then gorevler.crm_version end as assignment_version,
                   (select concat_ws(' ', u.ad, u.soyad) from kullanicilar u
                    where u.organizasyon_id = gorevler.organizasyon_id
                      and u.id = gorevler.atanan_kullanici_id) as technician
            """ + ASSIGNED + " and id = :id";
        return sql.query(DETAILS.formatted(query, DashboardRepository.PROGRESS_STATUSES, ""),
            tenant(organization, person).addValue("id", taskId),
            (rs, index) -> new DetailRow(ROW.mapRow(rs, index), rs.getString("technician"),
                    rs.getString("mobil_durumu"), instant(rs, "olusturulma_tarihi"), instant(rs, "baslama_tarihi"),
                    rs.getString("correction"), rs.getObject("birikmis_sure_ms", Long.class), instant(rs, "aktif_baslangic"),
                    rs.getObject("assignment_version", Long.class), instant(rs, "kabul_tarihi"),
                    rs.getObject("crm_gorev_id", Long.class), rs.getObject("crm_bakim_id", Long.class))).stream().findFirst();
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
