package com.elevora.mobile.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.namedparam.*;
import org.springframework.stereotype.Repository;

@Repository
@Profile("!bootstrap")
public class PerformanceRepository {
    private final NamedParameterJdbcTemplate jdbc;

    public PerformanceRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    private static final String SCOPE = """
        with assigned as (
          select id, organizasyon_id, crm_atama_id, kabul_tarihi, gorev_turu, crm_durumu,
            son_tarih, bitis_tarihi, olusturulma_tarihi, birikmis_sure_ms,
            (kabul_eden_id=:person and kabul_tarihi is not null and kabul_tarihi <= :now) as accepted,
            crm_durumu not in ('tamamlandi','kapatildi','iptal_edildi') as pending
          from gorevler
          where organizasyon_id=:org and atanan_kullanici_id=:person
            and crm_gorev_id is not null and crm_atama_id is not null and olusturulma_tarihi<=:now
        )
        """;

    private static final String TASKS = SCOPE + """
        , metrics as (
          select *,
            olusturulma_tarihi >= :start and olusturulma_tarihi < :end as created,
            accepted and bitis_tarihi >= kabul_tarihi and bitis_tarihi >= :start
              and bitis_tarihi < :end and bitis_tarihi <= :now as finished,
            case when birikmis_sure_ms > 0 then birikmis_sure_ms end as ms
          from assigned
        ), results as (
          select *, finished and crm_durumu='tamamlandi' as done from metrics
        )
        select count(*) filter(where created) as total,
          count(*) filter(where created and crm_durumu='iptal_edildi') as cancelled,
          count(*) filter(where created and accepted and crm_durumu='tamamlandi'
            and bitis_tarihi between kabul_tarihi and :now) as converted,
          count(*) filter(where finished and crm_durumu='kapatildi') as closed,
          count(*) filter(where pending) as pending,
          count(*) filter(where pending and bitis_tarihi is null and crm_durumu<>'onay_bekliyor'
            and son_tarih < :now) as overdue,
          count(*) filter(where crm_durumu='onay_bekliyor') as awaiting,
          count(*) filter(where crm_durumu='duzeltme_bekliyor') as correction,
          count(*) filter(where done) as completed,
          count(son_tarih) filter(where done) as dated,
          count(*) filter(where done and bitis_tarihi<=son_tarih) as timely,
          count(ms) filter(where done) as work_count, sum(ms) filter(where done) as work_ms,
          count(ms) filter(where done and gorev_turu='bakim') as maintenance_count,
          sum(ms) filter(where done and gorev_turu='bakim') as maintenance_ms,
          count(ms) filter(where done and gorev_turu='ariza') as intervention_count,
          sum(ms) filter(where done and gorev_turu='ariza') as intervention_ms
        from results
        """;

    private static final String DECISIONS = SCOPE + """
        , reviews as (
          select g.id, a.onay_durumu as outcome, a.onay_durumu in ('CRM_ONAY','YEREL_ONAY') as approved,
            case when a.degerlendirme_tarihi >= a.gonderilme_tarihi then
              extract(epoch from (a.degerlendirme_tarihi-a.gonderilme_tarihi))*1000 end as wait_ms
          from assigned g join onay_islemleri a on a.organizasyon_id=g.organizasyon_id and a.gorev_id=g.id
          where g.accepted and a.gonderen_kullanici_id=:person and a.gonderilme_tarihi>=g.kabul_tarihi
            and (a.crm_atama_id=g.crm_atama_id or
              (a.crm_atama_id is null and a.onay_durumu in ('YEREL_ONAY','YEREL_IADE')))
            and a.onay_durumu in ('CRM_ONAY','CRM_IADE','YEREL_ONAY','YEREL_IADE')
            and a.degerlendirme_tarihi>=g.kabul_tarihi and a.gonderilme_tarihi<=:now
            and a.degerlendirme_tarihi>=:start and a.degerlendirme_tarihi<:end and a.degerlendirme_tarihi<=:now
        )
        select count(*) filter(where approved) as approved, count(*) filter(where not approved) as returned,
          count(distinct id) filter(where not approved) as returned_tasks,
          count(*) filter(where outcome='CRM_ONAY') as crm_approved,
          count(*) filter(where outcome='CRM_IADE') as crm_returned,
          count(wait_ms) as samples, avg(wait_ms) as wait_ms,
          (select count(*) from assigned g join gorev_islem_gecmisi h
            on h.organizasyon_id=g.organizasyon_id and h.gorev_id=g.id
            where g.accepted and h.kullanici_id=:person and h.islem_turu='REVIZYON_BASLATILDI'
              and h.islem_tarihi>=g.kabul_tarihi and h.islem_tarihi>=:start
              and h.islem_tarihi<:end and h.islem_tarihi<=:now) as revisions
        from reviews
        """;

    public record Summary(Map<String,Object> tasks, Map<String,Object> decisions, Map<Long,Long> buckets) {}

    public Summary summary(long org, long person, Instant start, Instant end, Instant now,
                           String zone, boolean hourly) {
        var params = new MapSqlParameterSource("org", org).addValue("person", person)
                .addValue("start", Timestamp.from(start)).addValue("end", Timestamp.from(end))
                .addValue("now", Timestamp.from(now)).addValue("zone", zone);
        String bucket = hourly ? "floor(extract(epoch from (bitis_tarihi - cast(:start as timestamptz)))/3600)"
                : "cast(bitis_tarihi at time zone :zone as date) - cast(cast(:start as timestamptz) at time zone :zone as date)";
        Map<Long,Long> buckets = new HashMap<>();
        jdbc.query(SCOPE + "select " + bucket + """
                 as bucket, count(*) from assigned
                where accepted and crm_durumu='tamamlandi' and bitis_tarihi>=kabul_tarihi
                  and bitis_tarihi>=:start and bitis_tarihi<:end and bitis_tarihi<=:now group by 1
                """, params, rs -> { buckets.put(rs.getLong(1), rs.getLong(2)); });
        return new Summary(jdbc.queryForMap(TASKS, params), jdbc.queryForMap(DECISIONS, params), buckets);
    }
}
