package com.elevora.mobile.validation;

import java.awt.image.BufferedImage;
import java.io.*;
import java.security.*;
import java.util.*;
import javax.imageio.ImageIO;
import javax.imageio.stream.MemoryCacheImageInputStream;
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.rendering.PDFRenderer;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

public final class FileContent {
    private FileContent() {}

    public static String hash(byte[] bytes) {
        try { return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(bytes)); }
        catch (NoSuchAlgorithmException e) { throw new IllegalStateException(e); }
    }

    public static void validate(String name, String mime, byte[] data, long limit) {
        if (name == null || name.isBlank() || name.length() > 255 || name.contains("..")
                || name.contains("/") || name.contains("\\") || name.contains(":")
                || name.chars().anyMatch(Character::isISOControl) || data.length == 0 || data.length > limit)
            throw invalid();
        var lower = name.toLowerCase(Locale.ROOT);
        String expected = lower.endsWith(".pdf") ? "application/pdf" : lower.endsWith(".png") ? "image/png"
                : lower.endsWith(".jpg") || lower.endsWith(".jpeg") ? "image/jpeg" : "";
        if (expected.isEmpty() || !expected.equals(mime)) throw invalid();
        if (mime.equals("image/jpeg") && (data.length < 4 || data[data.length-2] != (byte)0xff
                || data[data.length-1] != (byte)0xd9)) throw invalid();
        if (mime.equals("image/png") && (data.length < 20 || !Arrays.equals(data,data.length-12,data.length,
                HexFormat.of().parseHex("0000000049454e44ae426082"),0,12))) throw invalid();
        render(data, mime, 0);
    }

    public record Preview(byte[] bytes, int pages) {}

    public static Preview render(byte[] data, String mime, int page) {
        try {
            if (mime.equals("application/pdf")) {
                if (!Arrays.equals(Arrays.copyOf(data, 5), "%PDF-".getBytes(java.nio.charset.StandardCharsets.US_ASCII)))
                    throw invalid();
                try (var pdf = Loader.loadPDF(data)) {
                    int pages = pdf.getNumberOfPages();
                    if (pdf.isEncrypted() || page < 0 || page >= pages) throw invalid();
                    var box = pdf.getPage(page).getCropBox();
                    float scale = 1600f / Math.max(box.getWidth(), box.getHeight());
                    if (!Float.isFinite(scale) || scale <= 0) throw invalid();
                    return encode(new PDFRenderer(pdf).renderImage(page, scale), pages);
                }
            }
            try (var input = new MemoryCacheImageInputStream(new ByteArrayInputStream(data))) {
                var reader = ImageIO.getImageReaders(input).next();
                try {
                    if (!("image/" + reader.getFormatName()).equalsIgnoreCase(mime)) throw invalid();
                    reader.setInput(input, true, true);
                    int width = reader.getWidth(0), height = reader.getHeight(0);
                    if ((long) width * height > 64000000) throw invalid();
                    var options = reader.getDefaultReadParam();
                    int step = Math.max(1, Math.max(width, height) / 1200);
                    options.setSourceSubsampling(step, step, 0, 0);
                    return encode(reader.read(0, options), 1);
                } finally { reader.dispose(); }
            }
        } catch (IOException | RuntimeException e) { throw invalid(); }
    }

    private static Preview encode(BufferedImage image, int pages) throws IOException {
        var out = new ByteArrayOutputStream();
        if (!ImageIO.write(image, "png", out)) throw invalid();
        return new Preview(out.toByteArray(), pages);
    }

    private static ResponseStatusException invalid() { return new ResponseStatusException(HttpStatus.BAD_REQUEST); }
}
