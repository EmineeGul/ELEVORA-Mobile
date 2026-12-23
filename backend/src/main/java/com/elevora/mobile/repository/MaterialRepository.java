package com.elevora.mobile.repository;

import com.elevora.mobile.dto.request.MaterialCommand;
import com.elevora.mobile.repository.MaintenanceRepository.Scope;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.namedparam.*;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.ObjectMapper;

@Repository
@Profile("!bootstrap")
public class MaterialRepository {
    private final NamedParameterJdbcTemplate sql;
    private final ObjectMapper json;
    public MaterialRepository(NamedParameterJdbcTemplate sql,ObjectMapper json) {
        this.sql=sql;
        this.json=json;
    }
    public record Catalog(long id,String code,String name,String category,String unit,boolean divisible,
                          boolean tracked,String brand,String model,boolean active) {}

    public List<Catalog> catalog(Scope s) {
        return sql.query("""
            select id,kod,ad,kategori,birim,bolunebilir,seri_takibi,marka,model,aktif
            from malzeme_katalogu where organizasyon_id=:organization order by ad
            """,s.parameters(),(r,i)->new Catalog(r.getLong(1),r.getString(2),r.getString(3),r.getString(4),
                r.getString(5),r.getBoolean(6),r.getBoolean(7),r.getString(8),r.getString(9),r.getBoolean(10)));
    }

    public Map<String,Object> state(Scope s) {
        return sql.queryForMap("""
            select d.kullanildi as used,coalesce(d.surum,0) as version,d.kayit_zamani as saved
            from gorevler g left join gorev_malzeme_durumu d on g.id=d.gorev_id
            where g.id=:task and g.organizasyon_id=:organization
            """,s.parameters());
    }

    public List<Map<String,Object>> fieldUsage(Scope s) {
        var rows = sql.queryForList("""
            select u.id,u.malzeme_adi as name,u.miktar::text as quantity,u.birim as unit,u.aciklama as description,
                   (select json_agg(x.seri order by x.id)::text from parca_serileri x
                    where x.organizasyon_id=u.organizasyon_id and x.gorev_id=u.gorev_id
                      and x.kullanim_id=u.id and x.sokulme is null) as serials,
                   p.ayrinti->>'oldName' as "oldName",p.ayrinti->>'oldBrand' as "oldBrand",
                   p.ayrinti->>'oldModel' as "oldModel",p.ayrinti->>'oldSerial' as "oldSerial",
                   p.ayrinti->>'unreadable' as unreadable,p.ayrinti->>'condition' as "condition",
                   p.ayrinti->>'disposition' as disposition,p.ayrinti->>'reason' as reason,p.ayrinti->>'other' as other
            from kullanilan_malzemeler u left join parca_degisimleri p
              on p.organizasyon_id=u.organizasyon_id and p.gorev_id=u.gorev_id
              and p.kullanim_id=u.id and p.silinme is null
            where u.organizasyon_id=:organization and u.gorev_id=:task and u.kullanici_id=:person
              and u.silinme is null order by u.id
            """,s.parameters());
        for (var row : rows) {
            if (row.get("serials") instanceof String values) row.put("serials",json.readTree(values));
        }
        return rows;
    }

    public List<Map<String,Object>> rows(Scope s) {
        var rows=sql.queryForList("""
            select u.id,u.katalog_id as "catalogId",u.malzeme_adi as name,u.birim as unit,
              u.miktar::text as quantity,u.aciklama as description,u.madde_id as "itemId",u.kullanim_tarihi as created,
              case when p.kullanim_id is null then 'USE' else 'PART' end as kind,p.ayrinti::text as details,
              null as reason,null as priority
            from kullanilan_malzemeler u left join parca_degisimleri p on u.id=p.kullanim_id
            where u.organizasyon_id=:organization and u.gorev_id=:task and u.silinme is null
            union all
            select n.id,n.katalog_id,c.ad,c.birim,n.miktar::text,n.aciklama,null,n.tarih,'NEED',null,n.neden,n.oncelik
            from malzeme_ihtiyaclari n join malzeme_katalogu c on n.katalog_id=c.id
            where n.organizasyon_id=:organization and n.gorev_id=:task and n.silinme is null order by created desc,kind,id
            """,s.parameters());
        for(var row:rows){
            var details=(String)row.remove("details");
            if(details!=null)row.put("part",json.readTree(details));
            if("USE".equals(row.get("kind")))row.put("serials",sql.queryForList("""
                select seri from parca_serileri where organizasyon_id=:organization and gorev_id=:task
                and kullanim_id=:id and sokulme is null order by id
                """,s.parameters().addValue("id",row.get("id")),String.class));
        }
        return rows;
    }

    private MapSqlParameterSource params(Scope s,MaterialCommand c) {
        return s.parameters().addValue("id",c.id()).addValue("catalog",c.catalogId())
            .addValue("request",c.requestId()).addValue("data",json.writeValueAsString(c))
            .addValue("qty",c.quantity()).addValue("note",c.description()).addValue("item",c.itemId())
            .addValue("reason",c.reason()).addValue("priority",c.priority()).addValue("used",c.used());
    }

    public Optional<Boolean> replay(Scope s,MaterialCommand c) {
        return sql.query("""
            select istek=cast(:data as jsonb) and kullanici_id=:person from malzeme_gecmisi
            where organizasyon_id=:organization and gorev_id=:task and istek_id=:request
            """,params(s,c),(r,i)->r.getBoolean(1)).stream().findFirst();
    }

    public void record(Scope s,MaterialCommand c,Long id,Boolean used) {
        var p=params(s,c).addValue("id",id).addValue("used",used);
        sql.update("""
            insert into gorev_malzeme_durumu(organizasyon_id,gorev_id,kullanildi,surum,kayit_zamani)
            values(:organization,:task,:used,1,now()) on conflict(gorev_id) do update
            set kullanildi=excluded.kullanildi,surum=gorev_malzeme_durumu.surum+1,kayit_zamani=now()
            """,p);
        sql.update("""
            insert into malzeme_gecmisi(organizasyon_id,gorev_id,kullanici_id,istek_id,istek,kayit_id)
            values(:organization,:task,:person,:request,cast(:data as jsonb),:id)
            """,p);
    }

    public long need(Scope s,MaterialCommand c) {
        var p=params(s,c);
        if(c.id()==null)return sql.queryForObject("""
            insert into malzeme_ihtiyaclari(organizasyon_id,gorev_id,katalog_id,miktar,neden,oncelik,aciklama)
            values(:organization,:task,:catalog,:qty,:reason,:priority,:note) returning id
            """,p,Long.class);
        sql.update("update malzeme_ihtiyaclari set "+(c.remove()?"silinme=now()":
            "miktar=:qty,neden=:reason,oncelik=:priority,aciklama=:note")+
            " where organizasyon_id=:organization and gorev_id=:task and id=:id",p);
        return c.id();
    }

    public long usage(Scope s,MaterialCommand c,Catalog cat) {
        var p=params(s,c);
        if(c.id()==null)return sql.queryForObject("""
            insert into kullanilan_malzemeler(organizasyon_id,gorev_id,kullanici_id,katalog_id,miktar,
                malzeme_adi,birim,aciklama,madde_id,kullanim_tarihi)
            values(:organization,:task,:person,:catalog,:qty,:name,:unit,:note,:item,now()) returning id
            """,p.addValue("name",cat.name()).addValue("unit",cat.unit()),Long.class);
        sql.update("update kullanilan_malzemeler set "+(c.remove()?"silinme=now()":
            "miktar=:qty,aciklama=:note,madde_id=:item")+
            " where organizasyon_id=:organization and gorev_id=:task and id=:id",p);
        return c.id();
    }

    public void part(Scope s,MaterialCommand c,long id) {
        var p=params(s,c).addValue("id",id);
        if(c.remove()){
            sql.update("""
                update parca_degisimleri set silinme=now()
                where organizasyon_id=:organization and gorev_id=:task and kullanim_id=:id
                """,p);
            return;
        }
        sql.update("""
            insert into parca_degisimleri(organizasyon_id,gorev_id,kullanim_id,katalog_id,ayrinti)
            values(:organization,:task,:id,:catalog,cast(:data as jsonb))
            on conflict(kullanim_id) do update set ayrinti=excluded.ayrinti
            """,p);
        sql.update("""
            delete from parca_fotograflari where organizasyon_id=:organization and gorev_id=:task and kullanim_id=:id
            """,p);
        for(String side:List.of("OLD","NEW")){
            var photo=side.equals("OLD")?c.oldPhoto():c.newPhoto();
            if(photo!=null)sql.update("""
                insert into parca_fotograflari(organizasyon_id,gorev_id,kullanim_id,dosya_id,taraf)
                values(:organization,:task,:id,:photo,:side)
                """,p.addValue("photo",photo).addValue("side",side));
        }
    }

    public boolean serials(Scope s,MaterialCommand c,long id,List<String> serials) {
        var p=params(s,c).addValue("id",id);
        if(c.id()!=null){
            var active=sql.queryForList("""
                select seri from parca_serileri where organizasyon_id=:organization and kullanim_id=:id
                and sokulme is null order by id
                """,p,String.class);
            if(!c.remove() && active.equals(serials) && "PART".equals(c.kind())){
                var old=sql.queryForList("""
                    select istek->>'oldSerial' from malzeme_gecmisi where organizasyon_id=:organization
                    and gorev_id=:task and kayit_id=:id and istek->>'kind'='PART' order by tarih desc limit 1
                    """,p,String.class);
                if(!old.isEmpty() && Objects.equals(old.get(0),c.oldSerial()))return true;
            }
            if(!c.remove() && "USE".equals(c.kind()) && active.equals(serials))return true;
            if(Boolean.TRUE.equals(sql.queryForObject("""
                select exists(select 1 from parca_serileri where kullanim_id=:id and sokum_gorevi<>:task)
                """,p,Boolean.class)))return false;
            sql.update("""
                update parca_serileri set sokulme=now(),sokum_gorevi=:task
                where organizasyon_id=:organization and kullanim_id=:id and sokulme is null
                """,p);
        }
        if(!c.remove() && "PART".equals(c.kind()) && !c.unreadable() && c.oldSerial()!=null && !c.oldSerial().isBlank()){
            sql.update("""
                update parca_serileri a set sokulme=now(),sokum_gorevi=:task
                from gorevler oldtask,gorevler currenttask
                where a.organizasyon_id=:organization and a.katalog_id=:catalog and a.sokulme is null
                and upper(btrim(a.seri))=upper(btrim(:oldSerial)) and oldtask.id=a.gorev_id and currenttask.id=:task
                and (a.gorev_id=:task or oldtask.crm_asansor_id=currenttask.crm_asansor_id)
                """,p.addValue("oldSerial",c.oldSerial()));
        }
        for(var serial:serials){
            if(sql.update("""
                insert into parca_serileri(organizasyon_id,gorev_id,kullanim_id,katalog_id,seri)
                values(:organization,:task,:id,:catalog,:serial) on conflict do nothing
                """,p.addValue("serial",serial))!=1)return false;
        }
        return true;
    }
}
