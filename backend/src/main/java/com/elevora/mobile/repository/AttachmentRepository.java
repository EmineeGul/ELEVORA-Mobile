package com.elevora.mobile.repository;

import com.elevora.mobile.dto.response.Attachment;
import com.elevora.mobile.dto.response.Attachment.Metadata;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
@Profile("!bootstrap")
public class AttachmentRepository {
    private final JdbcTemplate sql;
    public AttachmentRepository(JdbcTemplate sql) { this.sql = sql; }

    public record Entry(Attachment file, UUID request, String checksum, String key, boolean deleted) {}

    public List<Entry> entries(Scope s) {
        return sql.query("""
            select * from gorev_dosyalari where organizasyon_id=? and gorev_id=?
            order by yuklenme_tarihi desc,dosya_id
            """, (r,i) -> new Entry(new Attachment(r.getObject("dosya_id", UUID.class), r.getString("dosya_adi"),
                r.getString("mime_type"), r.getLong("dosya_boyutu"), r.getTimestamp("yuklenme_tarihi").toInstant(),
                r.getString("kategori"), r.getString("aciklama"), r.getObject("madde_id", Long.class)),
                r.getObject("istek_id", UUID.class), r.getString("dosya_checksum"), r.getString("depolama_referansi"),
                r.getTimestamp("silinme") != null), s.organization(), s.task());
    }

    public void lockQuota(Scope s) {
        sql.queryForObject("select id from organizasyonlar where id=? for no key update", Long.class, s.organization());
    }

    public long usage(Scope s) {
        return sql.queryForObject("""
            select coalesce(sum(dosya_boyutu),0) from gorev_dosyalari
            where organizasyon_id=? and temizleme is null
            """, Long.class, s.organization());
    }

    public boolean required(Scope s, long item) {
        return Boolean.TRUE.equals(sql.queryForObject("""
            select kanit_zorunlu from kontrol_listesi_maddeleri where organizasyon_id=? and id=?
            """, Boolean.class, s.organization(), item));
    }

    private String table(boolean pdf) { return pdf ? "saha_belgeleri" : "saha_fotograflari"; }
    private String category(boolean pdf) { return pdf ? "kategori" : "fotograf_kategorisi"; }

    public void insert(Scope s, Attachment f, UUID request, String hash) {
        sql.update("insert into " + table(f.document()) + " (" + category(f.document()) + """
            ,organizasyon_id,gorev_id,kullanici_id,dosya_id,istek_id,aciklama,madde_id,dosya_adi,mime_type,
            dosya_boyutu,depolama_referansi,dosya_checksum) values (?,?,?,?,?,?,?,?,?,?,?,?,?)
            """, f.category(), s.organization(), s.task(), s.person(), f.id(), request, f.description(), f.itemId(),
                f.name(), f.mime(), f.size(), f.id().toString(), hash);
        audit(s, f.id(), "DOSYA_EKLENDI");
    }

    public void change(Scope s, Attachment f, Metadata m) {
        String predicate = " where organizasyon_id=? and gorev_id=? and dosya_id=? and silinme is null";
        String update = "update " + table(f.document()) + " set guncelleme=now(), ";
        if (m == null) sql.update(update + "silinme=now()" + predicate, s.organization(), s.task(), f.id());
        else sql.update(update + category(f.document()) + "=?, aciklama=?, madde_id=?" + predicate,
                m.category(), m.description(), m.itemId(), s.organization(), s.task(), f.id());
        audit(s, f.id(), m == null ? "DOSYA_SILINDI" : "DOSYA_GUNCELLENDI");
    }

    private void audit(Scope s, UUID id, String event) {
        sql.update("""
            insert into gorev_islem_gecmisi(organizasyon_id,gorev_id,kullanici_id,islem_turu,aciklama)
            values (?,?,?,?,?)
            """, s.organization(), s.task(), s.person(), event, id.toString());
    }

    public List<UUID> expired(int days) {
        return sql.query("""
            select dosya_id from gorev_dosyalari where temizleme is null and silinme <= now()-make_interval(days=>?)
            and depolama_referansi=dosya_id::text
            """, (r,i) -> r.getObject(1, UUID.class), days);
    }

    public void cleaned(UUID id) {
        for (boolean pdf : List.of(true,false))
            sql.update("update " + table(pdf) + " set temizleme=now() where dosya_id=? and silinme is not null", id);
    }
}
