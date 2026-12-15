package com.elevora.mobile.repository;

import com.elevora.mobile.dto.response.MaintenanceOperation.*;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
@Profile("!bootstrap")
public class MaintenanceRepository {
    private final NamedParameterJdbcTemplate sql;

    public MaintenanceRepository(NamedParameterJdbcTemplate sql) {
        this.sql = sql;
    }

    public record Scope(long organization, long person, long task) {
        MapSqlParameterSource parameters() {
            return new MapSqlParameterSource("organization", organization)
                    .addValue("person", person).addValue("task", task);
        }
    }

    public record Form(long id, long version, boolean draft, String data, Instant savedAt) {}
    public record LegacyAnswer(long itemId, String value, String explanation) {}

    public Optional<Form> form(Scope scope) {
        return sql.query("""
            select id, taslak_kilit_surumu, form_durumu, mobil_taslak::text, guncellenme_tarihi
            from bakim_formlari where organizasyon_id = :organization and gorev_id = :task
            order by form_surumu desc limit 1
            """, scope.parameters(), (rs, index) -> new Form(rs.getLong(1), rs.getLong(2),
                "TASLAK".equals(rs.getString(3)), rs.getString(4),
                rs.getObject(5, OffsetDateTime.class).toInstant())).stream().findFirst();
    }

    public void create(Scope scope) {
        sql.update("""
            insert into bakim_formlari (organizasyon_id, gorev_id, kullanici_id, crm_bakim_id,
                baslangic_tarihi, crm_version, form_surumu)
            select organizasyon_id, id, :person, crm_bakim_id, baslama_tarihi, crm_version, 1
            from gorevler where organizasyon_id = :organization and id = :task
                and atanan_kullanici_id = :person
            on conflict (organizasyon_id, gorev_id, form_surumu) do nothing
            """, scope.parameters());
    }

    public boolean save(Scope scope, Form form, String data, Instant now) {
        return sql.update("""
            update bakim_formlari set mobil_taslak = cast(:data as jsonb),
                taslak_kilit_surumu = taslak_kilit_surumu + 1, guncellenme_tarihi = :now
            where organizasyon_id = :organization and gorev_id = :task
                and id = :form and form_durumu = 'TASLAK' and taslak_kilit_surumu = :version
            """, scope.parameters().addValue("form", form.id()).addValue("version", form.version())
                .addValue("data", data).addValue("now", now.atOffset(ZoneOffset.UTC))) == 1;
    }

    public List<Category> checklist(Scope scope) {
        var categories = new LinkedHashMap<Long, Category>();
        sql.query("""
            select l.id, l.baslik, m.id, m.baslik, m.aciklama, m.zorunlu_mu, m.uygulanamaz_izinli, m.guvenlik_kontrolu
            from kontrol_listeleri l
            left join kontrol_listesi_maddeleri m on m.organizasyon_id = l.organizasyon_id
                and m.kontrol_listesi_id = l.id
            where l.organizasyon_id = :organization and l.gorev_id = :task
            order by l.id, m.sira_no
            """, scope.parameters(), rs -> {
                long id = rs.getLong(1);
                String title = rs.getString(2);
                var category = categories.computeIfAbsent(id, key -> new Category(key, title, new ArrayList<>()));
                if (rs.getObject(3) != null) {
                    category.items().add(new Item(rs.getLong(3), rs.getString(4), rs.getString(5),
                            rs.getBoolean(6), rs.getBoolean(7), rs.getObject(8, Boolean.class)));
                }
            });
        return List.copyOf(categories.values());
    }

    public List<LegacyAnswer> legacyAnswers(Scope scope) {
        return sql.query("""
            select m.id, c.cevap #>> '{}', c.aciklama from kontrol_listesi_cevaplari c
            join kontrol_listesi_maddeleri m on m.organizasyon_id = c.organizasyon_id
                and m.id = c.kontrol_maddesi_id
            join kontrol_listeleri l on l.organizasyon_id = m.organizasyon_id and l.id = m.kontrol_listesi_id
            where l.organizasyon_id = :organization and l.gorev_id = :task order by m.id
            """, scope.parameters(), (rs, index) -> new LegacyAnswer(rs.getLong(1), rs.getString(2), rs.getString(3)));
    }

    public void saveAnswer(Scope scope, long item, String result, String explanation, String details, Instant now) {
        sql.update("""
            insert into kontrol_listesi_cevaplari (organizasyon_id, kontrol_maddesi_id, kullanici_id, cevap,
                aciklama, bakim_ayrintilari, tamamlanma_tarihi, guncellenme_tarihi)
            values (:organization, :item, :person, to_jsonb(cast(:result as text)), :explanation,
                cast(:details as jsonb), :now, :now)
            on conflict (organizasyon_id, kontrol_maddesi_id) do update
                set kullanici_id = excluded.kullanici_id, cevap = excluded.cevap,
                    aciklama = excluded.aciklama, bakim_ayrintilari = excluded.bakim_ayrintilari,
                    guncellenme_tarihi = excluded.guncellenme_tarihi
            """, scope.parameters().addValue("item", item).addValue("result", result)
                .addValue("explanation", explanation).addValue("details", details)
                .addValue("now", now.atOffset(ZoneOffset.UTC)));
    }

    public void recordIssue(Scope scope, String details, Instant now) {
        sql.update("""
            insert into gorev_islem_gecmisi (organizasyon_id, gorev_id, kullanici_id, islem_turu, aciklama, islem_tarihi)
            values (:organization, :task, :person, 'BAKIM_UYGUNSUZLUK_GECMISI', :details, :now)
            """, scope.parameters().addValue("details", details).addValue("now", now.atOffset(ZoneOffset.UTC)));
    }

    public List<Photo> photos(Scope scope) {
        return sql.query("""
            select id, fotograf_kategorisi, dosya_adi from saha_fotograflari
            where silinme is null and organizasyon_id = :organization and gorev_id = :task
            order by yuklenme_tarihi desc, id desc
            """, scope.parameters(), (rs, index) -> new Photo(rs.getLong(1), rs.getString(2), rs.getString(3)));
    }

    public List<Material> materials(Scope scope) {
        return sql.query("""
            select malzeme_adi, miktar, birim from kullanilan_malzemeler
            where silinme is null and organizasyon_id = :organization and gorev_id = :task order by id
            """, scope.parameters(), (rs, index) -> new Material(rs.getString(1), rs.getBigDecimal(2), rs.getString(3)));
    }
}
