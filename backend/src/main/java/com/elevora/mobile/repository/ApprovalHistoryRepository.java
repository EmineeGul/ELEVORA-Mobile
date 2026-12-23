package com.elevora.mobile.repository;

import com.elevora.mobile.dto.request.HistoryQuery;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import java.time.*;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.namedparam.*;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.*;

@Repository
@Profile("!bootstrap")
public class ApprovalHistoryRepository {
    private final NamedParameterJdbcTemplate sql;
    private final ObjectMapper json;

    public ApprovalHistoryRepository(NamedParameterJdbcTemplate sql, ObjectMapper json) {
        this.sql=sql;
        this.json=json;
    }

    private static final String ASSIGNED="""
        g.organizasyon_id=:organization and g.atanan_kullanici_id=:person
        and (not :admin or g.gorev_turu in ('ariza','kontrol'))
        """;
    private static final String OWN="""
        a.organizasyon_id=g.organizasyon_id and a.gorev_id=g.id and a.gonderen_kullanici_id=:person
        """;

    private JsonNode read(String query, MapSqlParameterSource p) {
        return sql.query(query,p,(rs,i)->json.readTree(rs.getString(1))).stream().findFirst().orElse(null);
    }

    private static final String LIST="""
        with records as (
          select g.id, g.gorev_no as number,g.baslik as title,g.gorev_turu as type,g.crm_durumu as status,
            g.oncelik as priority,g.crm_musteri_id as "customerId",g.crm_asansor_id as "elevatorId",
            g.planlanan_baslangic as scheduled,g.guncellenme_tarihi as updated,
            concat_ws(' ',u.ad,u.soyad) as technician,
            case when g.crm_durumu='iptal_edildi' then 'cancelled'
                 when g.crm_durumu in ('tamamlandi','kapatildi') then 'completed'
                 when g.crm_durumu='onay_bekliyor' then 'pending'
                 when g.crm_durumu='duzeltme_bekliyor' or
                   (g.crm_durumu='devam_ediyor' and a.onay_durumu in ('YEREL_IADE','CRM_IADE') and h.revision>=a.degerlendirme_tarihi)
                   then 'correction' end as category,
            a.id as submission,a.first_time as "firstSubmitted",a.gonderilme_tarihi as submitted,
            a.onay_durumu as decision,a.degerlendirme_tarihi as reviewed,
            coalesce(a.crm_degerlendiren_adi,nullif(concat_ws(' ',v.ad,v.soyad),'')) as reviewer,
            case when a.onay_durumu in ('CRM_IADE','YEREL_IADE') then a.degerlendirme_aciklamasi end as note,
            a.gonderim_icerigi#>>'{serviceReport,number}' as report,
            a.gonderim_icerigi#>>'{serviceReport,version}' as version,
            a.gonderim_icerigi->>'assessment' as assessment,
            a.gonderim_icerigi#>>'{delivery,status}' as "submittedSignature",
            a.gonderim_icerigi#>>'{serviceReport,savedAt}' as "reportTime",
            a.gonderim_icerigi->>'technician' as author,
            coalesce(g.birikmis_sure_ms,(a.gonderim_icerigi->>'milliseconds')::bigint)
              + case when g.aktif_baslangic is null then 0 else greatest(0,extract(epoch from (now()-g.aktif_baslangic))*1000)::bigint end as milliseconds,
            r.rapor_no as "currentNumber",r.rapor_surumu as "currentVersion",
            case when r.id is null then null
                 when g.crm_durumu='devam_ediyor' and (r.beyan_tarihi is null or r.beyan_tarihi<h.revision
                   or f.saved>r.beyan_tarihi or m.last_time>r.beyan_tarihi or h.file_time>r.beyan_tarihi) then 'DRAFT'
                 when d.gecersiz_zamani is null and d.durum='SIGNED' then 'SIGNED'
                 when r.beyan_tarihi is not null then 'READY' else 'DRAFT' end as "reportState",
            case when d.gecersiz_zamani is not null or (d.durum in ('SIGNED','UNSIGNED') and
                    (d.rapor_surumu<>r.rapor_surumu or d.rapor_ozeti<>r.icerik_ozeti or
                     g.crm_durumu='devam_ediyor' and (r.beyan_tarihi is null or r.beyan_tarihi<h.revision
                     or f.saved>r.beyan_tarihi or m.last_time>r.beyan_tarihi or h.file_time>r.beyan_tarihi))) then 'INVALID'
                 when d.durum in ('SIGNED','UNSIGNED') then d.durum
                 when d.durum='DRAFT' then 'EMPTY'
                 else coalesce(a.gonderim_icerigi#>>'{delivery,status}','EMPTY') end as signature,
            greatest(h.last_time,a.gonderilme_tarihi,a.degerlendirme_tarihi,d.olusturulma_tarihi,
              r.guncellenme_tarihi,f.saved,m.last_time,g.bitis_tarihi,g.olusturulma_tarihi) as activity,
            exists(select from bildirimler b where b.organizasyon_id=g.organizasyon_id and b.gorev_id=g.id
              and b.kullanici_id=:person and not b.okundu_mu and b.bildirim_turu in ('ONAY_SONUCU','DUZELTME')
              and a.degerlendirme_tarihi is not null and b.olusturulma_tarihi>=a.gonderilme_tarihi) as fresh,
            c.islem_tarihi as cancelled,c.aciklama as reason,c.actor as "cancelledBy"
          from gorevler g join kullanicilar u on u.id=g.atanan_kullanici_id and u.organizasyon_id=g.organizasyon_id
          left join lateral (select a.*,min(gonderilme_tarihi) over() first_time from onay_islemleri a
            where %s order by form_surumu desc limit 1) a on true
          left join kullanicilar v on v.id=a.degerlendiren_kullanici_id and v.organizasyon_id=g.organizasyon_id
          left join lateral (select max(islem_tarihi) last_time,
            max(islem_tarihi) filter(where islem_turu in ('DOSYA_EKLENDI','DOSYA_SILINDI','DOSYA_GUNCELLENDI')) file_time,
            max(islem_tarihi) filter(where islem_turu='REVIZYON_BASLATILDI' and kullanici_id=:person) revision
            from gorev_islem_gecmisi where organizasyon_id=g.organizasyon_id and gorev_id=g.id) h on true
          left join lateral (select x.islem_tarihi,x.aciklama,nullif(concat_ws(' ',z.ad,z.soyad),'') actor
            from gorev_islem_gecmisi x left join kullanicilar z on z.id=x.kullanici_id and z.organizasyon_id=x.organizasyon_id
            where x.organizasyon_id=g.organizasyon_id and x.gorev_id=g.id and x.yeni_durum='iptal_edildi'
            order by x.islem_tarihi desc,x.id desc limit 1) c on g.crm_durumu='iptal_edildi'
          left join lateral (select max(tarih) last_time from malzeme_gecmisi where organizasyon_id=g.organizasyon_id
            and gorev_id=g.id and kullanici_id=:person) m on true
          left join lateral (select max(t.saved) saved from (
            select guncellenme_tarihi saved from bakim_formlari where organizasyon_id=g.organizasyon_id and gorev_id=g.id
                and kullanici_id=:person and taslak_kilit_surumu>0
            union all select guncellenme_tarihi from ariza_mudahale_formlari where organizasyon_id=g.organizasyon_id
                and gorev_id=g.id and kullanici_id=:person and taslak_kilit_surumu>0) t) f on true
          left join servis_raporlari r on r.organizasyon_id=g.organizasyon_id and r.gorev_id=g.id and r.hazirlayan_kullanici_id=:person
          left join lateral (select * from musteri_imzalari where organizasyon_id=g.organizasyon_id
            and gorev_id=g.id and kullanici_id=:person and kayit_surumu is not null order by kayit_surumu desc limit 1) d on true
          where %s and g.crm_durumu in ('onay_bekliyor','duzeltme_bekliyor','devam_ediyor','tamamlandi','kapatildi','iptal_edildi')
        ), filtered as (
          select * from records where category is not null %s
        ), selected as (
          select * from filtered where (:status='all' or category=:status)
        )
        select jsonb_build_object('counts',jsonb_build_object('all',count(*),
          'pending',count(*) filter(where category='pending'),'correction',count(*) filter(where category='correction'),
          'completed',count(*) filter(where category='completed'),'cancelled',count(*) filter(where category='cancelled')),
          'total',(select count(*) from selected),
          'revision',(select md5(string_agg(concat_ws('/',id,activity,updated,category,priority,submission,signature),',' order by id)) from selected),
          'items',coalesce((select jsonb_agg(page) from (select * from selected order by %s,id desc limit :limit offset :offset) page),'[]'))
        from filtered
        """;

    public JsonNode list(Scope s,boolean admin,HistoryQuery q,ZoneId zone,boolean stats) {
        var p=s.parameters().addValue("admin",admin).addValue("status",q.status())
            .addValue("limit",stats?0:q.size()).addValue("offset",(long)q.page()*q.size());
        var conditions=new StringBuilder();
        if(q.dateFrom()!=null) {
            conditions.append(" and activity>=:start and activity<:end");
            p.addValue("start",q.dateFrom().atStartOfDay(zone).toOffsetDateTime())
             .addValue("end",q.dateTo().plusDays(1).atStartOfDay(zone).toOffsetDateTime());
        }
        if(q.type()!=null) {conditions.append(" and type=:type");p.addValue("type",q.type());}
        if(q.signature()!=null) {conditions.append(" and signature=:signature");p.addValue("signature",q.signature());}
        if(q.customerId()!=null) {conditions.append(" and \"customerId\"=:customer");p.addValue("customer",q.customerId());}
        if(q.elevatorId()!=null) {conditions.append(" and \"elevatorId\"=:lift");p.addValue("lift",q.elevatorId());}
        if(q.search()!=null && !q.search().isBlank()) {
            String search="""
                concat_ws(' ',number,title,report,"currentNumber","customerId","elevatorId",type,
                 case type when 'bakim' then 'Periyodik Bakım' when 'ariza' then 'Arıza Müdahalesi'
                 when 'kontrol' then 'Servis Kontrolü' end)
                """;
            conditions.append(" and strpos("+TaskRepository.normalize(search)+","+TaskRepository.normalize(":term")+")>0");
            p.addValue("term",q.search().strip());
        }
        String order=switch(q.sort()) {
            case "oldest" -> "activity asc";
            case "updated" -> "updated desc";
            case "priority" -> "case priority when 'kritik' then 1 when 'yuksek' then 2 when 'orta' then 3 else 4 end,activity desc";
            default -> "activity desc";
        };
        return read(LIST.formatted(OWN,ASSIGNED,conditions,order),p);
    }

    public JsonNode options(Scope s,boolean admin,boolean customer,String search) {
        String field=customer?"crm_musteri_id":"crm_asansor_id";
        return read("select coalesce(jsonb_agg(t.id),'[]') from (select distinct "+field+" id from gorevler g where "
            +ASSIGNED+" and strpos("+field+"::text,:term)>0 order by id limit 50) t",
            s.parameters().addValue("admin",admin).addValue("term",search));
    }

    public JsonNode reviews(Scope s,boolean admin,int page) {
        return read("""
            select coalesce(jsonb_agg(t),'[]') from (select a.id,a.form_surumu as sequence,
              a.gonderilme_tarihi as submitted,a.degerlendirme_tarihi as reviewed,a.degerlendirme_aciklamasi as note,
              a.onay_durumu as decision,coalesce(a.crm_degerlendiren_adi,nullif(concat_ws(' ',v.ad,v.soyad),'')) as reviewer,
              a.gonderim_icerigi#>>'{serviceReport,number}' as report,
              a.gonderim_icerigi#>>'{serviceReport,version}' as version,
              a.gonderim_icerigi#>>'{delivery,status}' as signature,
              a.gonderim_icerigi#>>'{delivery,fields,name}' as recipient,
              a.gonderim_icerigi#>>'{delivery,fields,authority}' as authority,
              a.gonderim_icerigi#>>'{delivery,fields,reason}' as reason,
              a.gonderim_icerigi#>>'{delivery,fields,explanation}' as explanation,
              a.gonderim_icerigi#>>'{delivery,deliveredAt}' as delivered,
              (select min(islem_tarihi) from gorev_islem_gecmisi where organizasyon_id=:organization
               and gorev_id=:task and kullanici_id=:person and islem_turu='REVIZYON_BASLATILDI'
               and islem_tarihi>=a.degerlendirme_tarihi and a.onay_durumu in ('YEREL_IADE','CRM_IADE')) as revision
             from gorevler g join onay_islemleri a on %s
             left join kullanicilar v on v.id=a.degerlendiren_kullanici_id and v.organizasyon_id=g.organizasyon_id
             where %s and g.id=:task order by a.gonderilme_tarihi,a.id limit 21 offset :offset) t
            """.formatted(OWN,ASSIGNED),s.parameters().addValue("admin",admin).addValue("offset",20L*page));
    }

    public JsonNode snapshot(Scope s,boolean admin,long submission) {
        return read("""
            select jsonb_build_object('company',o.firma_adi,'submission',a.id,'sequence',a.form_surumu,
              'submitted',a.gonderilme_tarihi,'reviewed',a.degerlendirme_tarihi,'decision',a.onay_durumu,
              'note',a.degerlendirme_aciklamasi,'reviewer',coalesce(a.crm_degerlendiren_adi,nullif(concat_ws(' ',v.ad,v.soyad),'')),
              'content',a.gonderim_icerigi-'delivery','signature',a.gonderim_icerigi#>>'{delivery,status}')
            from gorevler g join onay_islemleri a on %s join organizasyonlar o on o.id=g.organizasyon_id
            left join kullanicilar v on v.id=a.degerlendiren_kullanici_id and v.organizasyon_id=g.organizasyon_id
            where %s and g.id=:task and a.id=:submission and a.gonderim_icerigi#>>'{serviceReport,number}' is not null
            """.formatted(OWN,ASSIGNED),s.parameters().addValue("admin",admin).addValue("submission",submission));
    }

    public JsonNode timeline(Scope s,int page) {
        return read("""
            with submissions as (
              select * from onay_islemleri where organizasyon_id=:organization and gorev_id=:task and gonderen_kullanici_id=:person
            ), events(moment,kind,actor,note,ref,source) as (
              select islem_tarihi,islem_turu,kullanici_id,
                case when yeni_durum='iptal_edildi' then aciklama end,null::text,'h'||id
              from gorev_islem_gecmisi where organizasyon_id=:organization and gorev_id=:task
                and (kullanici_id=:person or kullanici_id is null or yeni_durum in ('iptal_edildi','atandi'))
                and (islem_turu not in ('ONAYA_GONDERILDI','DUZELTME_ISTENDI','GOREV_ONAYLANDI')
                  or not exists(select from onay_islemleri where organizasyon_id=:organization and gorev_id=:task))
              union all
              select gonderilme_tarihi,case when row_number() over(order by gonderilme_tarihi,id)=1 then 'ONAYA_GONDERILDI'
                  else 'TEKRAR_GONDERILDI' end,gonderen_kullanici_id,null,form_surumu::text,'s'||id from submissions
              union all
              select degerlendirme_tarihi,case when onay_durumu in ('YEREL_ONAY','CRM_ONAY') then 'GOREV_ONAYLANDI'
                else 'DUZELTME_ISTENDI' end,degerlendiren_kullanici_id,degerlendirme_aciklamasi,form_surumu::text,'a'||id
                from submissions where degerlendirme_tarihi is not null and onay_durumu in ('YEREL_ONAY','CRM_ONAY','YEREL_IADE','CRM_IADE')
              union all
              select girisim_zamani,durum,kullanici_id,null,rapor_surumu::text,'d'||id from musteri_imzalari
                where organizasyon_id=:organization and gorev_id=:task and kullanici_id=:person and durum in ('SIGNED','UNSIGNED')
              union all
              select tarih,case when istek->>'remove'='true' then 'REMOVE' when istek->>'id' is not null then 'UPDATE' else istek->>'kind' end,kullanici_id,null,null,istek_id::text
                from malzeme_gecmisi where organizasyon_id=:organization and gorev_id=:task and kullanici_id=:person
              union all
              select distinct moment,kind,:person,null,version,kind||version from (
                select gonderim_icerigi#>>'{serviceReport,version}' version,
                  (gonderim_icerigi#>>'{serviceReport,savedAt}')::timestamptz saved,
                  (gonderim_icerigi#>>'{serviceReport,declaredAt}')::timestamptz declared,
                  (gonderim_icerigi->>'savedAt')::timestamptz technical from submissions
                union all select rapor_surumu::text,guncellenme_tarihi,beyan_tarihi,null from servis_raporlari
                  where organizasyon_id=:organization and gorev_id=:task and hazirlayan_kullanici_id=:person
              ) r cross join lateral (values (saved,'REPORT'),(declared,'DECLARED'),(technical,'FORM')) t(moment,kind)
              where moment is not null
            )
            select coalesce(jsonb_agg(t),'[]') from (select moment,kind,note,ref,
             coalesce((select a.crm_degerlendiren_adi from submissions a where e.source='a'||a.id),
                       nullif(concat_ws(' ',u.ad,u.soyad),'')) actor
             from events e left join kullanicilar u on u.organizasyon_id=:organization and u.id=e.actor
             order by moment,source limit 21 offset :offset) t
            """,s.parameters().addValue("offset",20L*page));
    }
}
