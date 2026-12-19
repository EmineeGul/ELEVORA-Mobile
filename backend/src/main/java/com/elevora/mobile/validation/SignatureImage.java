package com.elevora.mobile.validation;

import java.io.*;
import java.nio.ByteBuffer;
import java.util.*;
import javax.imageio.ImageIO;
import javax.imageio.stream.MemoryCacheImageInputStream;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

public final class SignatureImage {
    private SignatureImage() {}

    public static byte[] decode(String encoded) {
        if (encoded==null || encoded.length()>700000) throw invalid();
        try {
            byte[] data=Base64.getDecoder().decode(encoded);
            if (data.length<45 || data.length>524288 || ByteBuffer.wrap(data).getLong()!=0x89504e470d0a1a0aL)
                throw invalid();
            var header=ByteBuffer.wrap(data);
            int width=header.getInt(16), height=header.getInt(20);
            if (width<200 || width>2048 || height<100 || height>1024) throw invalid();
            validateChunks(data);
            try (var stream=new MemoryCacheImageInputStream(new ByteArrayInputStream(data))) {
                var reader=ImageIO.getImageReadersByFormatName("png").next();
                java.awt.image.BufferedImage image;
                try {
                    reader.setInput(stream,true,true);
                    image=reader.read(0);
                } finally { reader.dispose(); }
                if (image==null || image.getWidth()!=width || image.getHeight()!=height) throw invalid();
                int count=0, left=width, right=0, top=height, bottom=0;
                for (int y=0;y<height;y++) for (int x=0;x<width;x++) {
                    int pixel=image.getRGB(x,y);
                    if ((pixel>>>24)!=255) throw invalid();
                    if (((pixel>>16)&255)<128 && ((pixel>>8)&255)<150 && (pixel&255)<180) {
                        count++;
                        left=Math.min(left,x);
                        right=Math.max(right,x);
                        top=Math.min(top,y);
                        bottom=Math.max(bottom,y);
                    }
                }
                if (count<35 || count>width*height/2 || right-left<16 || bottom-top<8) throw invalid();
            }
            return data;
        } catch (IOException | RuntimeException ex) { throw invalid(); }
    }

    private static void validateChunks(byte[] data) {
        var buffer=ByteBuffer.wrap(data);
        buffer.position(8);
        var crc=new java.util.zip.CRC32();
        while (buffer.remaining()>=12) {
            int length=buffer.getInt();
            if (length<0 || length>buffer.remaining()-8) throw invalid();
            crc.reset();
            crc.update(data,buffer.position(),length+4);
            int type=buffer.getInt();
            buffer.position(buffer.position()+length);
            if (buffer.getInt()!=(int)crc.getValue()) throw invalid();
            if (type==0x49454e44) { // IEND
                if (length!=0 || buffer.hasRemaining()) throw invalid();
                return;
            }
        }
        throw invalid();
    }

    private static ResponseStatusException invalid() {
        return new ResponseStatusException(HttpStatus.UNPROCESSABLE_CONTENT);
    }
}
