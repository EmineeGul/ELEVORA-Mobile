package com.elevora.mobile.integration;

import java.sql.DriverManager;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import static org.junit.jupiter.api.Assertions.*;

class DeliveryMigrationTests {
    @Test
    @EnabledIfEnvironmentVariable(named="DELIVERY_UPGRADE_DB_URL", matches=".+")
    void upgradesIsolatedV8AndPreservesSignatureTable() throws Exception {
        String url=System.getenv("DELIVERY_UPGRADE_DB_URL");
        assertTrue(url.matches("jdbc:postgresql://127[.]0[.]0[.]1:[0-9]+/elevora_delivery_upgrade_test"));
        String user=System.getenv("AUTH_TEST_DB_USER");
        String password=System.getenv().getOrDefault("AUTH_TEST_DB_PASSWORD","");
        var v8=Flyway.configure().dataSource(url,user,password).target("8").load();
        v8.migrate();
        assertEquals("8",v8.info().current().getVersion().toString());
        try (var connection=DriverManager.getConnection(url,user,password);
             var sql=connection.createStatement()) {
            long oid;
            try (var rows=sql.executeQuery("select 'musteri_imzalari'::regclass::oid")) {
                assertTrue(rows.next());
                oid=rows.getLong(1);
            }
            sql.execute("""
                with org as (
                    insert into organizasyonlar(crm_organizasyon_id,firma_adi,zaman_dilimi)
                    values (19,'V8 test','Europe/Istanbul') returning id
                )
                insert into gorevler(organizasyon_id,gorev_no,baslik,gorev_turu,oncelik,crm_durumu,
                    mobil_durumu,crm_version,son_senkronizasyon_tarihi,birikmis_sure_ms)
                select id,'V8-019','Test','bakim','orta','tamamlandi','DONDURULDU',1,now(),42000 from org
                """);
            var latest=Flyway.configure().dataSource(url,user,password).load();
            assertEquals(6,latest.migrate().migrationsExecuted);
            latest.validate();
            assertEquals("14",latest.info().current().getVersion().toString());
            assertEquals(0,latest.migrate().migrationsExecuted);
            try (var rows=sql.executeQuery("""
                select count(*) from gorevler g where gorev_no='V8-019' and crm_durumu='tamamlandi'
                  and mobil_durumu='DONDURULDU' and birikmis_sure_ms=42000
                  and not exists(select from musteri_imzalari where gorev_id=g.id)
                """)) {
                assertTrue(rows.next());
                assertEquals(1,rows.getInt(1));
            }
            try (var rows=sql.executeQuery("""
                select 'musteri_imzalari'::regclass::oid,
                  (select count(*) from flyway_schema_history where success and version is not null),
                  (select count(*) from pg_index where indrelid='musteri_imzalari'::regclass and indisvalid
                    and indexrelid::regclass::text in ('ux_imza_aktif','ux_imza_dosya','ux_imza_tekrar','ix_imza_rapor')),
                  (select count(*) from pg_constraint where conrelid='musteri_imzalari'::regclass
                    and confrelid='servis_raporlari'::regclass and convalidated and cardinality(conkey)=3)
                """)) {
                assertTrue(rows.next());
                assertEquals(oid,rows.getLong(1));
                assertEquals(14,rows.getInt(2));
                assertEquals(4,rows.getInt(3));
                assertEquals(1,rows.getInt(4));
            }
        }
    }
}
