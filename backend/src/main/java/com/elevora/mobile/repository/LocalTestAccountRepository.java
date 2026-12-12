package com.elevora.mobile.repository;

import com.elevora.mobile.enums.MobileRole;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
@Profile("local-provision")
public class LocalTestAccountRepository {
    private final JdbcClient sql;

    public LocalTestAccountRepository(JdbcClient sql) {
        this.sql = sql;
    }

    public long organization(String name) {
        sql.sql("select 1 from pg_advisory_xact_lock(7307002)").query(Integer.class).single();
        return sql.sql("""
                select id from organizasyonlar where crm_organizasyon_id is null and firma_adi = :name
                """).param("name", name).query(Long.class).optional().orElseGet(() -> sql.sql("""
                insert into organizasyonlar (firma_adi, aktif_mi, zaman_dilimi)
                values (:name, true, 'Europe/Istanbul') returning id
                """).param("name", name).query(Long.class).single());
    }

    public boolean hasAccount(long organizationId, String email, MobileRole role) {
        return sql.sql("""
                select u.organizasyon_id = :org and u.crm_kullanici_id is null and
                       u.parola_hash is not null and coalesce(r.rol_kodu = :role, false)
                from kullanicilar u
                left join kullanici_rolleri a on a.organizasyon_id = u.organizasyon_id and a.kullanici_id = u.id
                left join roller r on r.id = a.rol_id
                where lower(btrim(u.eposta)) = :email
                """).param("org", organizationId).param("email", email).param("role", role.name())
                .query(Boolean.class).optional().map(matches -> {
                    if (!matches) {
                        throw new IllegalStateException("A conflicting account already uses a test email");
                    }
                    return true;
                }).orElse(false);
    }

    public void createAccount(long organizationId, String email, String firstName, String lastName,
                              String title, String hash, MobileRole role) {
        long userId = sql.sql("""
                insert into kullanicilar (organizasyon_id, eposta, ad, soyad, unvan,
                    aktif_mi, mobil_erisim_aktif_mi, parola_hash)
                values (:org, :email, :firstName, :lastName, :title, true, true, :hash) returning id
                """).param("org", organizationId).param("email", email)
                .param("firstName", firstName).param("lastName", lastName).param("title", title)
                .param("hash", hash).query(Long.class).single();
        int assigned = sql.sql("""
                insert into kullanici_rolleri (organizasyon_id, kullanici_id, rol_id)
                select :org, :userId, id from roller where rol_kodu = :role
                """).param("org", organizationId).param("userId", userId).param("role", role.name()).update();
        if (assigned != 1) {
            throw new IllegalStateException("The required test account role is missing");
        }
    }
}
