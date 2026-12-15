package com.elevora.mobile.unit;

import com.elevora.mobile.service.impl.PrivateAttachmentStorage;
import com.elevora.mobile.validation.FileContent;
import java.io.ByteArrayOutputStream;
import java.nio.file.*;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.web.server.ResponseStatusException;
import static org.junit.jupiter.api.Assertions.*;

class FileContentTests {
    @Test void validatesBytesIndependentlyOfNameAndMime() throws Exception {
        var output = new ByteArrayOutputStream();
        javax.imageio.ImageIO.write(new java.awt.image.BufferedImage(4,4,1),"jpg",output);
        var data = output.toByteArray();
        FileContent.validate("a.jpeg","image/jpeg",data,data.length);
        for (String name : new String[]{"../a.jpg","a.exe","a.png","a\\a.jpg","a:1.jpg"})
            assertThrows(ResponseStatusException.class,()->FileContent.validate(name,"image/jpeg",data,data.length));
        assertThrows(ResponseStatusException.class,()->FileContent.validate("a.jpg","image/jpeg",data,data.length-1));
        assertThrows(ResponseStatusException.class,()->FileContent.validate("a.png","image/png",data,data.length));
        assertThrows(ResponseStatusException.class,()->FileContent.validate("a.pdf","application/pdf",new byte[0],10));
        assertThrows(ResponseStatusException.class,()->FileContent.validate("a.pdf","application/pdf","%PDF-invalid".getBytes(),100));
    }

    @Test void corruptionNeverReturnsContent(@TempDir Path root) throws Exception {
        var store = new PrivateAttachmentStorage(root);
        var key = UUID.randomUUID();
        byte[] data = {1,2,3};
        store.put(key,data);
        String hash = FileContent.hash(data);
        assertArrayEquals(data,store.read(key,hash));
        Files.write(root.resolve(key.toString()),new byte[]{4});
        assertThrows(ResponseStatusException.class,()->store.read(key,hash));
    }
}
