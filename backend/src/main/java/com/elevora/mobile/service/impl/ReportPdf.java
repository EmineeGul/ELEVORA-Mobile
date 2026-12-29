package com.elevora.mobile.service.impl;

import java.io.*;
import java.text.Normalizer;
import java.time.Instant;
import java.util.*;
import org.apache.pdfbox.pdmodel.*;
import org.apache.pdfbox.pdmodel.common.PDRectangle;
import org.apache.pdfbox.pdmodel.font.PDType0Font;
import tools.jackson.databind.JsonNode;

final class ReportPdf {
    private final PDDocument document;
    private final PDType0Font regular,bold;
    private PDPageContentStream stream;
    private float y;
    private final String reference;

    static byte[] render(JsonNode data,Instant now) throws IOException {
        try(var doc=new PDDocument(); var out=new ByteArrayOutputStream()) {
            var writer=new ReportPdf(doc,data);
            try { writer.write(data,now); }
            finally { if(writer.stream!=null) writer.stream.close(); }
            doc.save(out);
            return out.toByteArray();
        }
    }

    private ReportPdf(PDDocument doc,JsonNode data) throws IOException {
        document=doc;
        regular=font("Regular");
        bold=font("Bold");
        reference="ELEVORA   /   Gönderim #"+data.get("submission").asLong()+"   /   "+status(data);
    }

    private PDType0Font font(String style) throws IOException {
        try(var in=ReportPdf.class.getResourceAsStream("/fonts/NotoSans-"+style+".ttf")) {
            if(in==null) throw new IOException("Font");
            return PDType0Font.load(document,in);
        }
    }

    private static String status(JsonNode data) {
        return switch(data.path("decision").asString()) {
            case "CRM_ONAY","YEREL_ONAY" -> "Yönetici Tarafından Onaylandı";
            case "CRM_IADE","YEREL_IADE" -> "Düzeltme İstendi";
            case "YEREL_BEKLIYOR","CRM_BEKLIYOR" -> "Yönetici Onayı Bekleniyor";
            default -> "Onay doğrulanamadı";
        };
    }

    private void draw(String value,boolean heading) throws IOException {
        stream.beginText();
        stream.setFont(heading?bold:regular,heading?12:10);
        stream.setNonStrokingColor(heading?new java.awt.Color(0,112,114):new java.awt.Color(16,45,79));
        stream.newLineAtOffset(42,y);
        stream.showText(value);
        stream.endText();
        y-=heading?21:16;
    }

    private void line(String value,boolean heading) throws IOException {
        if(y<50) {
            if(stream!=null) stream.close();
            if(document.getNumberOfPages()>=300) throw new IOException("Page limit");
            var page=new PDPage(PDRectangle.A4);
            document.addPage(page);
            stream=new PDPageContentStream(document,page);
            y=798;
            draw(reference+"   /   Sayfa "+document.getNumberOfPages(),true);
            y-=9;
        }
        draw(value,heading);
    }

    private void text(String value,boolean heading) throws IOException {
        var font=heading?bold:regular;
        for(String paragraph:Normalizer.normalize(value,Normalizer.Form.NFC).split("\\R")) {
            var buffer=new StringBuilder();
            float width=0;
            for(int offset=0;offset<paragraph.length();) {
                int code=paragraph.codePointAt(offset);
                offset+=Character.charCount(code);
                String glyph=Character.isISOControl(code)?" ":Character.toString(code);
                float units;
                try { units=font.getStringWidth(glyph); }
                catch(IllegalArgumentException e) { glyph="?";units=font.getStringWidth(glyph); }
                float step=units*(heading?12:10)/1000;
                if(width+step>505) {
                    int split=buffer.lastIndexOf(" ");
                    if(split<1) split=buffer.length();
                    line(buffer.substring(0,split),heading);
                    buffer=new StringBuilder(buffer.substring(split).stripLeading());
                    width=font.getStringWidth(buffer.toString())*(heading?12:10)/1000;
                }
                buffer.append(glyph);
                width+=step;
            }
            if(!buffer.isEmpty()) line(buffer.toString(),heading);
        }
    }

    private static String field(JsonNode node,String key) { return node.path(key).asString("—"); }

    private void write(JsonNode data,Instant now) throws IOException {
        var c=data.path("content");
        var r=c.path("serviceReport");
        var task=c.path("task");
        var draft=c.path("draft");
        text("Servis Raporu   /   "+field(r,"number")+"   /   Sürüm "+field(r,"version"),true);
        text(field(data,"company")+"   •   "+field(task,"number")+"   •   "+field(task,"title"),false);
        text("Müşteri #"+field(task,"customerId")+"   Asansör #"+field(task,"elevatorId")+"   Görev tarihi "+field(task,"scheduled"),false);
        text("Teknisyen   "+field(c,"technician")+"   /   Gönderim sürümü "+field(data,"sequence"),false);
        text("Rapor kayıt tarihi   "+field(r,"savedAt"),false);
        text("Gönderim   "+field(data,"submitted")+"   /   PDF üretimi   "+now,false);
        text(status(data),true);
        text("Değerlendiren   "+field(data,"reviewer")+"   /   "+field(data,"reviewed"),false);
        text(field(data,"note"),false);
        text(switch(field(data,"signature")) {
            case "SIGNED" -> "Müşteri İmzası Alındı";
            case "UNSIGNED" -> "Müşteri İmzası Alınamadı";
            default -> "Teslim kaydı bulunmuyor";
        },false);
        if ("UNSIGNED".equals(field(data,"signature")) && data.hasNonNull("delivery")) {
            var fields=data.path("delivery").path("fields");
            text("Müşteri teslim onayı yok. İmza alınmama nedeni   "+field(fields,"reason"),false);
            text("Gerekçe   "+field(fields,"explanation"),false);
        }
        text("Teknik işlem özeti",true);
        text(field(r,"description"),false);
        text("Değerlendirme   "+field(c,"assessment"),false);
        text("Öneriler   "+field(r,"recommendations"),false);
        for(var suggestion:r.path("suggestions")) text(switch(suggestion.asString()) {
            case "MONITOR" -> "Takip kontrolü";
            case "SERVICE" -> "Ek teknik müdahale";
            case "PART" -> "Yedek parça temini";
            case "SAFETY" -> "Güvenlik uyarısı";
            case "NONE" -> "Ek öneri bulunmuyor";
            default -> "Diğer";
        },false);
        for(String key:List.of("inspection","serviceEvaluation","diagnosisNotes","interventionNotes","resolution","notes","followUpNotes")) {
            if(!field(draft,key).isBlank() && draft.hasNonNull(key)) text(field(draft,key),false);
        }
        text("Teknisyen beyanı   "+field(r,"declaredAt"),false);
        text("Kontrol ve test sonuçları",true);
        var titles=new HashMap<Long,String>();
        for(var category:c.path("categories")) for(var item:category.path("items"))
            titles.put(item.path("id").asLong(),field(item,"title"));
        for(String key:List.of("checks","answers")) for(var check:draft.path(key)) {
            String result=switch(field(check,"result")) {
                case "SUITABLE","PASSED" -> "Uygun";
                case "NONCONFORMING","FAILED" -> "Uygunsuz";
                case "NOT_APPLICABLE" -> "Uygulanamaz";
                default -> "Yapılmadı";
            };
            text(titles.getOrDefault(check.path("itemId").asLong(),"Madde #"+field(check,"itemId"))+"   /   "+result+
                ("CRITICAL".equals(field(check,"severity"))?"   KRİTİK":"")+"   "+field(check,"explanation"),false);
        }
        text("Malzeme ve parçalar",true);
        if(c.path("materials").isEmpty()) text("Kayıt yok",false);
        for(var item:c.path("materials")) {
            String kind=switch(field(item,"kind")) {case "NEED" -> "İhtiyaç";case "PART" -> "Parça";default -> "Kullanım";};
            text(kind+"   "+field(item,"name")+"   "+field(item,"quantity")+" "+field(item,"unit")+"   "+field(item,"description"),false);
        }
        text("Bu çıktı resmi uygunluk belgesi veya nitelikli elektronik imzalı belge değildir.",false);
    }
}
