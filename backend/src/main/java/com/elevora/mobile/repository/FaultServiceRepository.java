package com.elevora.mobile.repository;

import com.elevora.mobile.dto.response.FaultServiceOperation.Report;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
@Profile("!bootstrap")
public class FaultServiceRepository {
    private final NamedParameterJdbcTemplate sql;

    public FaultServiceRepository(NamedParameterJdbcTemplate sql) {
        this.sql = sql;
    }

    public record Form(long id, long version, boolean editable, String draft, Instant savedAt,
                       String legacyDiagnosis, String legacyIntervention, String legacyResolution, String legacyOutcome) {}

    public Optional<Form> form(Scope scope) {
        return sql.query("""
            select id, taslak_kilit_surumu, form_durumu, mobil_taslak::text, guncellenme_tarihi,
                nullif(concat_ws(chr(10), ariza_tanimi, ariza_nedeni), ''), yapilan_mudahale, cozum_aciklamasi, cozum_durumu
            from ariza_mudahale_formlari where organizasyon_id = :organization and gorev_id = :task
            order by form_surumu desc limit 1
            """, scope.parameters(), (rs, index) -> new Form(rs.getLong(1), rs.getLong(2),
                "TASLAK".equals(rs.getString(3)), rs.getString(4),
                rs.getObject(5, OffsetDateTime.class).toInstant(), rs.getString(6), rs.getString(7),
                rs.getString(8), rs.getString(9))).stream().findFirst();
    }

    public void create(Scope scope) {
        sql.update("""
            insert into ariza_mudahale_formlari
                (organizasyon_id, gorev_id, kullanici_id, crm_destek_id, baslangic_tarihi, crm_version, form_surumu)
            select organizasyon_id, id, :person, crm_destek_id, baslama_tarihi, 0, 1
            from gorevler where id = :task and organizasyon_id = :organization and atanan_kullanici_id = :person
            on conflict (organizasyon_id, gorev_id, form_surumu) do nothing
            """, scope.parameters());
    }

    public boolean save(Scope scope, Form form, String draft, Instant now) {
        return sql.update("""
            update ariza_mudahale_formlari
            set mobil_taslak = cast(:draft as jsonb), taslak_kilit_surumu = taslak_kilit_surumu + 1,
                guncellenme_tarihi = :now
            where id = :id and organizasyon_id = :organization and gorev_id = :task
                and form_durumu = 'TASLAK' and taslak_kilit_surumu = :version
            """, scope.parameters().addValue("draft", draft).addValue("id", form.id())
                .addValue("version", form.version()).addValue("now", now.atOffset(ZoneOffset.UTC))) == 1;
    }

    public Report report(Scope scope) {
        return sql.queryForObject("""
            select crm_destek_id, aciklama from gorevler
            where id = :task and organizasyon_id = :organization and atanan_kullanici_id = :person
            """, scope.parameters(), (rs, index) -> new Report(rs.getObject(1, Long.class), null, rs.getString(2)));
    }

    public void recordCheckChange(Scope scope, String previous, Instant now) {
        sql.update("""
            insert into gorev_islem_gecmisi
                (organizasyon_id, gorev_id, kullanici_id, islem_turu, aciklama, islem_tarihi)
            values (:organization, :task, :person, 'SERVIS_KONTROL_GECMISI', :previous, :now)
            """, scope.parameters().addValue("previous", previous).addValue("now", now.atOffset(ZoneOffset.UTC)));
    }
}
