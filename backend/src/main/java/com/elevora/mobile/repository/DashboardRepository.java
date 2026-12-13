package com.elevora.mobile.repository;

import com.elevora.mobile.entity.DashboardTask;
import java.time.Instant;
import java.util.List;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.Repository;

public interface DashboardRepository extends Repository<DashboardTask, Long> {
    String ASSIGNED = """
        from gorevler cross join lateral (
            select case when mobil_durumu = 'CALISILIYOR' and crm_durumu in ('acik','atandi')
                        then 'devam_ediyor' else crm_durumu end as task_status
        ) state
        where organizasyon_id = :organization and atanan_kullanici_id = :person
        """;
    String TODAY = " and planlanan_baslangic >= :start and planlanan_baslangic < :end and crm_durumu <> 'iptal_edildi' ";
    String OPEN = " and crm_durumu not in ('tamamlandi', 'kapatildi', 'iptal_edildi') ";
    String URGENT = " and oncelik in ('yuksek', 'kritik') ";
    String PENDING_STATUSES = "'acik','atandi','duzeltme_bekliyor'";
    String DASHBOARD_PENDING_STATUSES = PENDING_STATUSES + ",'onay_bekliyor'";
    String PROGRESS_STATUSES = "'devam_ediyor','sorun_devam_ediyor'";
    String COMPLETED_STATUSES = "'tamamlandi','kapatildi'";
    String TASK = """
        select id, gorev_no as number, baslik as title, gorev_turu as type,
               task_status as status, oncelik as priority,
               crm_musteri_id as "customerId", crm_asansor_id as "elevatorId",
               planlanan_baslangic as scheduled
        """;
    String BY_SCHEDULE = " order by planlanan_baslangic nulls last, id ";

    @Query(value = "select zaman_dilimi from organizasyonlar where id = :organization", nativeQuery = true)
    String zone(long organization);

    @Query(value = """
        select count(*) as total,
               count(*) filter (where task_status in (""" + DASHBOARD_PENDING_STATUSES + """
               )) as pending,
               count(*) filter (where task_status in (""" + PROGRESS_STATUSES + """
               )) as "inProgress",
               count(*) filter (where crm_durumu in (""" + COMPLETED_STATUSES + """
               )) as completed
        """ + ASSIGNED + TODAY, nativeQuery = true)
    Counts daily(long organization, long person, Instant start, Instant end);

    @Query(value = TASK + ", null as description " + ASSIGNED + TODAY + BY_SCHEDULE + "limit 3", nativeQuery = true)
    List<TaskRow> today(long organization, long person, Instant start, Instant end);

    @Query(value = TASK + ", left(aciklama, 500) as description " + ASSIGNED + OPEN + URGENT
        + " order by case oncelik when 'kritik' then 0 else 1 end, planlanan_baslangic nulls last, id limit 10",
        nativeQuery = true)
    List<TaskRow> urgent(long organization, long person);

    @Query(value = "select count(*) " + ASSIGNED + OPEN + URGENT, nativeQuery = true)
    long urgentCount(long organization, long person);

    @Query(value = TASK + ", null as description " + ASSIGNED + OPEN
        + " and gorev_turu = 'bakim' and planlanan_baslangic > :now " + BY_SCHEDULE + "limit 10", nativeQuery = true)
    List<TaskRow> maintenance(long organization, long person, Instant now);

    @Query(value = """
        select count(*) from bildirimler
        where organizasyon_id = :organization and kullanici_id = :person and not okundu_mu
        """, nativeQuery = true)
    long unread(long organization, long person);

    interface Counts {
        long getTotal();
        long getPending();
        long getInProgress();
        long getCompleted();
    }

    interface TaskRow {
        long getId();
        String getNumber();
        String getTitle();
        String getType();
        String getStatus();
        String getPriority();
        String getDescription();
        Long getCustomerId();
        Long getElevatorId();
        Instant getScheduled();
    }
}
