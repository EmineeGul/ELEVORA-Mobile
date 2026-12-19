package com.elevora.mobile.service.impl;

import static org.junit.jupiter.api.Assertions.*;
import java.time.Instant;
import java.util.Map;
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.text.PDFTextStripper;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;

class ReportPdfTests {
    @Test
    void preservesTurkishAndLongLinesWithoutEmbeddingSignatureImages() throws Exception {
        var data=new ObjectMapper().valueToTree(Map.of(
            "submission",27,"sequence",2,"company","Ölçüm Şirketi","decision","YEREL_IADE","signature","SIGNED",
            "note","Şaft ölçümü\n"+"Çığ ve ısı ölçümü. ".repeat(85),
            "content",Map.of("serviceReport",Map.of("number","SR-27","version",5,
                    "description","İĞÜŞÖÇ ıiğüşöç\n"+"a".repeat(1800)),
                "draft",Map.of("notes","Güvenlik kontrolü\n".repeat(95)+"Son satır tamamlandı",
                    "answers",java.util.List.of(Map.of("itemId",7,"result","NONCONFORMING","severity","CRITICAL"))),
                "materials",java.util.List.of(Map.of("kind","PART","name","Kapı yayı","quantity",2,"unit","adet")),
                "delivery",Map.of("png","SENSITIVE_TEST_IMAGE"))));
        byte[] bytes=ReportPdf.render(data,Instant.EPOCH);
        try(var pdf=Loader.loadPDF(bytes)) {
            assertTrue(pdf.getNumberOfPages()>=3);
            String text=new PDFTextStripper().getText(pdf);
            assertTrue(text.contains("İĞÜŞÖÇ ıiğüşöç"));
            assertTrue(text.contains("Son satır tamamlandı"));
            assertTrue(text.contains("Kapı yayı") && text.contains("KRİTİK"));
            assertFalse(text.contains("SENSITIVE_TEST_IMAGE"));
            assertEquals(95,text.split("Güvenlik kontrolü",-1).length-1);
            for(var page:pdf.getPages()) assertFalse(page.getResources().getXObjectNames().iterator().hasNext());
        }
    }
}
