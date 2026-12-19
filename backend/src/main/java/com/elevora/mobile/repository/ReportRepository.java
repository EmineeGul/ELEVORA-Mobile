package com.elevora.mobile.repository;

import com.elevora.mobile.dto.request.ReportDraft;
import com.elevora.mobile.dto.response.ServiceReport.*;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import java.time.OffsetDateTime;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.ObjectMapper;

@Repository
@Profile("!bootstrap")
public class ReportRepository {
    private final NamedParameterJdbcTemplate sql;
    private final ObjectMapper json;

    public ReportRepository(NamedParameterJdbcTemplate sql, ObjectMapper json) {
        this.sql = sql;
        this.json = json;
    }

    public String deliveryStatus(Scope s) {
        return sql.query("""
            select case when gecersiz_zamani is null then durum else 'INVALID' end
            from musteri_imzalari where organizasyon_id=:organization and gorev_id=:task
              and kullanici_id=:person and kayit_surumu is not null order by kayit_surumu desc limit 1
            """,s.parameters(),(r,i)->r.getString(1)).stream().findFirst().orElse(null);
    }

    public Draft find(Scope s) {
        return sql.query("""
            select * from servis_raporlari where organizasyon_id=:organization and gorev_id=:task
            """, s.parameters(), (r,i) -> new Draft(r.getString("rapor_no"), r.getLong("rapor_surumu"),
                r.getLong("kilit_surumu"), r.getString("rapor_aciklamasi"), r.getString("musteri_onerileri"),
                List.of(json.readValue(r.getString("oneri_turleri"),String[].class)), r.getLong("hazirlayan_kullanici_id"),
                r.getObject("beyan_kullanici_id",Long.class),
                r.getTimestamp("beyan_tarihi")==null ? null : r.getTimestamp("beyan_tarihi").toInstant(),
                r.getString("icerik_ozeti"),r.getTimestamp("guncellenme_tarihi").toInstant()))
                .stream().findFirst().orElse(null);
    }

    public boolean save(Scope s, ReportDraft d, String hash, long version) {
        var p = s.parameters().addValue("description",d.description()).addValue("notes",d.recommendations())
                .addValue("options",json.writeValueAsString(d.suggestions())).addValue("version",version)
                .addValue("hash",hash).addValue("lock",d.lockVersion()).addValue("declare",d.declared());
        return sql.update(d.lockVersion()==0 ? """
            insert into servis_raporlari(organizasyon_id,gorev_id,hazirlayan_kullanici_id,rapor_aciklamasi,
              musteri_onerileri,oneri_turleri,rapor_surumu,kilit_surumu,icerik_ozeti,
              beyan_kullanici_id,beyan_tarihi,beyan_icerik_ozeti)
            values (:organization,:task,:person,:description,:notes,cast(:options as jsonb),:version,1,:hash,
              case when :declare then :person end,case when :declare then now() end,case when :declare then :hash end)
            on conflict (organizasyon_id,gorev_id) do nothing
            """ : """
            update servis_raporlari set hazirlayan_kullanici_id=:person,rapor_aciklamasi=:description,
              musteri_onerileri=:notes,oneri_turleri=cast(:options as jsonb),rapor_surumu=:version,
              kilit_surumu=kilit_surumu+1,icerik_ozeti=:hash,guncellenme_tarihi=now(),
              beyan_kullanici_id=case when :declare then :person end,
              beyan_tarihi=case when :declare then now() end,beyan_icerik_ozeti=case when :declare then :hash end
            where organizasyon_id=:organization and gorev_id=:task and kilit_surumu=:lock
            """,p)==1;
    }

    public List<Long> evidenceItems(Scope s) {
        return sql.queryForList("""
            select m.id from kontrol_listeleri l join kontrol_listesi_maddeleri m
              on m.organizasyon_id=l.organizasyon_id and m.kontrol_listesi_id=l.id
            where l.organizasyon_id=:organization and l.gorev_id=:task and m.kanit_zorunlu
            order by m.id
            """,s.parameters(),Long.class);
    }

    public List<Event> events(Scope s) {
        return sql.query("""
            select islem_turu,islem_tarihi from gorev_islem_gecmisi
            where organizasyon_id=:organization and gorev_id=:task order by islem_tarihi,id
            """,s.parameters(),(r,i)->new Event(r.getString(1),r.getTimestamp(2).toInstant()));
    }

    public WorkflowRepository.Pending latest(Scope s) {
        return sql.query("""
            select id,gorev_id,gonderen_kullanici_id,gonderilme_tarihi,gonderim_icerigi
            from onay_islemleri where organizasyon_id=:organization and gorev_id=:task
            and gonderen_kullanici_id=:person order by form_surumu desc limit 1
            """,s.parameters(),(r,i)->new WorkflowRepository.Pending(r.getLong(1),r.getLong(2),r.getLong(3),
                r.getObject(4,OffsetDateTime.class),r.getString(5))).stream().findFirst().orElse(null);
    }
}
