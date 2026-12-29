package com.elevora.mobile.repository;

import com.elevora.mobile.dto.request.DeliveryRequest.Fields;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import java.time.Instant;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.ObjectMapper;

@Repository
@Profile("!bootstrap")
public class DeliveryRepository {
    private final NamedParameterJdbcTemplate sql;
    private final ObjectMapper json;

    public DeliveryRepository(NamedParameterJdbcTemplate sql, ObjectMapper json) {
        this.sql=sql;
        this.json=json;
    }

    public record Entry(long id, long version, long owner, String status, Fields fields,
            long reportVersion, String hash, String key, String checksum, Instant attempt,
            Instant signed, String invalidated, String declaration, String declarationVersion) {}

    public boolean requiresNewSignature(Scope s, long reportVersion) {
        return Boolean.TRUE.equals(sql.queryForObject("""
            select exists(select 1 from musteri_imzalari
                where organizasyon_id=:organization and gorev_id=:task
                  and durum='SIGNED' and rapor_surumu<>:reportVersion)
            """, s.parameters().addValue("reportVersion", reportVersion), Boolean.class));
    }

    public Entry latest(Scope s) {
        return sql.query("""
            select * from musteri_imzalari where organizasyon_id=:organization and gorev_id=:task
             and kayit_surumu is not null order by kayit_surumu desc limit 1
            """,s.parameters(),(r,i)->new Entry(r.getLong("id"),r.getLong("kayit_surumu"),
                r.getLong("kullanici_id"),r.getString("durum"),json.readValue(r.getString("bilgiler"),Fields.class),
                r.getLong("rapor_surumu"),r.getString("rapor_ozeti"),r.getString("imza_depolama_referansi"),
                r.getString("imza_checksum"),r.getTimestamp("girisim_zamani")==null?null:r.getTimestamp("girisim_zamani").toInstant(),
                r.getTimestamp("imza_tarihi")==null?null:r.getTimestamp("imza_tarihi").toInstant(),
                r.getString("gecersiz_nedeni"),r.getString("beyan"),r.getString("beyan_surumu")))
                .stream().findFirst().orElse(null);
    }

    public boolean insert(Scope s, boolean maintenance, long version, String status, Fields fields,
            String snapshot, String declaration, String declarationVersion, UUID key, String checksum) {
        var p=s.parameters().addValue("version",version).addValue("status",status)
            .addValue("fields",json.writeValueAsString(fields)).addValue("snapshot",snapshot)
            .addValue("name",fields.name()).addValue("declaration",declaration).addValue("dv",declarationVersion)
            .addValue("key",key==null?null:key.toString()).addValue("checksum",checksum).addValue("maintenance",maintenance);
        sql.update("""
            update musteri_imzalari set gecersiz_nedeni='REPLACED',gecersiz_zamani=clock_timestamp()
            where organizasyon_id=:organization and gorev_id=:task and kayit_surumu is not null
              and gecersiz_zamani is null
            """,p);
        String table=maintenance?"bakim_formlari":"ariza_mudahale_formlari";
        return sql.update("""
            insert into musteri_imzalari(organizasyon_id,gorev_id,kullanici_id,imzalayan_adi,imza_depolama_referansi,
              imza_checksum,onaylanan_form_surumu,bakim_form_surumu,ariza_form_surumu,durum,rapor_id,rapor_surumu,
              rapor_ozeti,rapor_kopyasi,kayit_surumu,bilgiler,beyan,beyan_surumu,girisim_zamani,teslim_zamani,imza_tarihi)
            select :organization,:task,:person,:name,:key,:checksum,f.form_surumu,
              case when :maintenance then f.form_surumu end,case when not :maintenance then f.form_surumu end,
              :status,r.id,r.rapor_surumu,r.icerik_ozeti,cast(:snapshot as jsonb),:version,cast(:fields as jsonb),
              :declaration,:dv,case when :status<>'DRAFT' then now() end,
              case when :status='SIGNED' then now() end,case when :status='SIGNED' then now() end
            from servis_raporlari r join %s f using(organizasyon_id,gorev_id)
            where r.organizasyon_id=:organization and r.gorev_id=:task and f.kullanici_id=:person
              and f.form_durumu='TASLAK' order by f.form_surumu desc limit 1
            on conflict (organizasyon_id,imza_checksum) where durum='SIGNED' do nothing
            """.formatted(table),p)==1;
    }
}
