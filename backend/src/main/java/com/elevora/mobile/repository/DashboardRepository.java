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
    String OPEN = " and crm_durumu not in ('tamamlandi', 'kapatildi', 'iptal_edildi') ";
    String HIGH_PRIORITY = "oncelik in ('yuksek', 'kritik')";
    String URGENT = " and " + HIGH_PRIORITY + " ";
    String PENDING_STATUSES = "'acik','atandi','duzeltme_bekliyor'";
    String DASHBOARD_PENDING_STATUSES = PENDING_STATUSES + ",'onay_bekliyor'";
    String PROGRESS_STATUSES = "'devam_ediyor','sorun_devam_ediyor'";
    String COMPLETED_STATUSES = "'tamamlandi','kapatildi'";
    // Assignment notifications are tied to the recipient, including on reassignment.
    String TODAY = """
         and crm_durumu <> 'iptal_edildi' and (
             (planlanan_baslangic >= :start and planlanan_baslangic < :end)
             or (planlanan_baslangic is null and exists (
                 select 1 from bildirimler b
                 where b.organizasyon_id = gorevler.organizasyon_id
                   and b.kullanici_id = gorevler.atanan_kullanici_id
                   and b.gorev_id = gorevler.id and (b.bildirim_turu = 'GOREV_ATAMA'
                       or (b.bildirim_turu='ARIZA' and b.baslik='Acil arıza atandı'))
                   and b.olusturulma_tarihi >= :start and b.olusturulma_tarihi < :end
             ))
         )
        """;
    String DAILY_SCOPE = " and (task_status in (" + PROGRESS_STATUSES + ")"
            + " or (task_status in (" + DASHBOARD_PENDING_STATUSES + ")"
            + " and (planlanan_baslangic is null or (planlanan_baslangic >= :start and planlanan_baslangic < :end)))"
            + " or (task_status in (" + COMPLETED_STATUSES + ") and bitis_tarihi >= :start and bitis_tarihi < :end)) ";
    String TASK = """
        select id, crm_gorev_id as "crmTaskId", gorev_no as number, baslik as title, gorev_turu as type,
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
        """ + ASSIGNED + DAILY_SCOPE, nativeQuery = true)
    Counts daily(long organization, long person, Instant start, Instant end);

    @Query(value = """
        select count(*) as total,
               count(*) filter (where gorev_turu = 'bakim') as maintenance,
               count(*) filter (where gorev_turu in ('ariza','kontrol')) as "faultService"
        """ + ASSIGNED + " and crm_durumu in (" + COMPLETED_STATUSES + ")"
        + " and bitis_tarihi >= :start and bitis_tarihi < :end", nativeQuery = true)
    MonthlyCompletions monthlyCompletions(long organization, long person, Instant start, Instant end);

    interface MonthlyCompletions {
        long getTotal();
        long getMaintenance();
        long getFaultService();
    }

    String UNFINISHED = " bitis_tarihi is null and task_status not in ('tamamlandi', 'kapatildi', 'onay_bekliyor') ";
    String UPCOMING = "gorev_turu = 'bakim' and planlanan_baslangic > :now "
            + "and planlanan_baslangic <= :upcomingEnd and " + UNFINISHED;
    String OVERDUE = "son_tarih is not null and son_tarih < :now and " + UNFINISHED;

    @Query(value = """
        select count(*) filter (where planlanan_baslangic >= :start and planlanan_baslangic < :end) as today,
               count(*) filter (where planlanan_baslangic >= :weekStart and planlanan_baslangic < :weekEnd) as "thisWeek",
        """ + "count(*) filter (where " + UPCOMING + ") as \"upcomingMaintenance\", "
        + "count(*) filter (where " + OVERDUE + ") as overdue "
        + ASSIGNED + " and crm_durumu <> 'iptal_edildi' ", nativeQuery = true)
    CalendarCounts calendarCounts(long organization, long person, Instant start, Instant end,
                                  Instant weekStart, Instant weekEnd, Instant now, Instant upcomingEnd);

    @Query(value = "select * from (" + TASK + ", son_tarih as deadline, "
            + "(planlanan_baslangic >= :start and planlanan_baslangic < :end) is true as today, "
            + "(planlanan_baslangic >= :weekStart and planlanan_baslangic < :weekEnd) is true as \"thisWeek\", "
            + "(" + UPCOMING + ") is true as upcoming, (" + OVERDUE + ") is true as overdue, "
            + "(" + HIGH_PRIORITY + OPEN + ") is true as urgent "
            + ASSIGNED + " and crm_durumu <> 'iptal_edildi') tasks "
            + "where \"thisWeek\" or upcoming or overdue or urgent order by scheduled nulls last, id",
            nativeQuery = true)
    List<CalendarItem> calendarItems(long organization, long person, Instant now, Instant upcomingEnd,
                                     Instant start, Instant end, Instant weekStart, Instant weekEnd);

    interface CalendarItem extends TaskRow {
        boolean getToday();
        boolean getThisWeek();
        Instant getDeadline();
        boolean getUpcoming();
        boolean getOverdue();
        boolean getUrgent();
    }

    interface CalendarCounts {
        long getToday();
        long getThisWeek();
        long getUpcomingMaintenance();
        long getOverdue();
    }

    @Query(value = TASK + ", null as description " + ASSIGNED + TODAY + BY_SCHEDULE + "limit 3", nativeQuery = true)
    List<TaskRow> today(long organization, long person, Instant start, Instant end);

    @Query(value = TASK + ", left(aciklama, 500) as description " + ASSIGNED + OPEN + URGENT
        + " order by case oncelik when 'kritik' then 0 else 1 end, planlanan_baslangic nulls last, id limit 10",
        nativeQuery = true)
    List<TaskRow> urgent(long organization, long person);

    @Query(value = "select count(*) " + ASSIGNED + OPEN + URGENT, nativeQuery = true)
    long urgentCount(long organization, long person);

    @Query(value = TASK + ", null as description " + ASSIGNED + OPEN
        + " and planlanan_baslangic > :now and " + UNFINISHED + BY_SCHEDULE + "limit 10", nativeQuery = true)
    List<TaskRow> maintenance(long organization, long person, Instant now);

    @Query(value = """
        select count(*) from bildirimler
        where organizasyon_id = :organization and kullanici_id = :person and not okundu_mu
        """, nativeQuery = true)
    long unread(long organization, long person);

    @Query(value = """
        select coalesce(max(id),0) from bildirimler
        where organizasyon_id=:organization and kullanici_id=:person and not okundu_mu
        """, nativeQuery = true)
    long latestUnread(long organization, long person);

    @org.springframework.data.jpa.repository.Modifying
    @Query(value = """
        insert into bildirimler(organizasyon_id,kullanici_id,gorev_id,bildirim_turu,baslik,mesaj,olay_kimligi)
        select g.organizasyon_id,g.atanan_kullanici_id,g.id,'BAKIM_HATIRLATMA','Yarın bakım var',
               concat(g.gorev_no,' numaralı bakım yarın planlandı.'),
               cast(md5(concat('maintenance:',g.id,':',cast(:dayKey as text))) as uuid)
        from gorevler g join bildirim_tercihleri p on p.organizasyon_id=g.organizasyon_id
            and p.kullanici_id=g.atanan_kullanici_id and p.bakim_hatirlatmalari
        where g.organizasyon_id=:organization and g.atanan_kullanici_id=:person
          and g.gorev_turu='bakim' and g.crm_durumu in ('acik','atandi') and g.baslama_tarihi is null
          and g.planlanan_baslangic>=:tomorrow and g.planlanan_baslangic<:afterTomorrow
        on conflict (organizasyon_id,kullanici_id,olay_kimligi) do nothing
        """, nativeQuery = true)
    void remind(long organization, long person, Instant tomorrow, Instant afterTomorrow, String dayKey);

    interface Counts {
        long getTotal();
        long getPending();
        long getInProgress();
        long getCompleted();
    }

    interface TaskRow {
        long getId();
        Long getCrmTaskId();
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
