package com.levymtmr.brasas;

import java.io.*;
import java.net.*;
import java.security.MessageDigest;
import java.util.Locale;

final class ReleaseFiles {
    private static final String ROOT = "https://github.com/levymtmr/my-tatics-game/releases/";
    interface Progress { void received(long bytes, long total) throws IOException; }

    static String manifest() throws IOException {
        return text(ROOT + "latest/download/update.json?check=" + System.currentTimeMillis());
    }

    static String folder(String version) throws IOException {
        if (!version.matches("[0-9]{1,6}\\.[0-9]{1,6}\\.[0-9]{1,6}"))
            throw new IOException("Versão inválida");
        return ROOT + "download/v" + version + "/";
    }

    static String checksum(String version) throws IOException {
        String hash = text(folder(version) + "brasas.apk.sha256").trim().split("\\s+")[0];
        if (!hash.matches("[a-f0-9]{64}")) throw new IOException("SHA-256 inválido");
        return hash;
    }

    static void download(String version, File part, Progress progress) throws IOException {
        try (FileOutputStream out = new FileOutputStream(part)) {
            copy(folder(version) + "brasas.apk", out, 256L << 20, progress);
        }
    }

    static String hash(File file) throws Exception {
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        try (InputStream in = new FileInputStream(file)) {
            byte[] buf = new byte[65536];
            int n;
            while ((n = in.read(buf)) != -1) digest.update(buf, 0, n);
        }
        StringBuilder hex = new StringBuilder();
        for (byte b : digest.digest()) hex.append(String.format(Locale.ROOT, "%02x", b & 255));
        return hex.toString();
    }

    private static String text(String url) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        copy(url, out, 65536, null);
        return out.toString("UTF-8");
    }

    private static void copy(String address, OutputStream out, long limit, Progress progress) throws IOException {
        URL url = new URL(address);
        for (int hop = 0; hop < 6; hop++) {
            String host = url.getHost();
            if (!url.getProtocol().equals("https") ||
                !(host.equals("github.com") || host.endsWith(".githubusercontent.com")))
                throw new IOException("Origem inválida");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            try {
                conn.setInstanceFollowRedirects(false);
                conn.setUseCaches(false);
                conn.setConnectTimeout(15000);
                conn.setReadTimeout(30000);
                conn.setRequestProperty("Cache-Control", "no-cache");
                conn.setRequestProperty("Accept-Encoding", "identity");
                conn.setRequestProperty("User-Agent", "Brasas-Taticas-Android");
                int status = conn.getResponseCode();
                if (status >= 300 && status <= 308 && conn.getHeaderField("Location") != null) {
                    url = new URL(url, conn.getHeaderField("Location"));
                    continue;
                }
                if (status != 200) throw new IOException("HTTP " + status);
                long total = conn.getContentLengthLong();
                if (total > limit) throw new IOException("Tamanho inválido");
                long bytes = 0;
                try (InputStream in = conn.getInputStream()) {
                    byte[] buf = new byte[65536];
                    int n;
                    while ((n = in.read(buf)) != -1) {
                        bytes += n;
                        if (bytes > limit) throw new IOException("Limite excedido");
                        out.write(buf, 0, n);
                        if (progress != null) progress.received(bytes, total);
                    }
                }
                if (bytes == 0 || (total >= 0 && bytes != total)) throw new EOFException();
                return;
            } finally { conn.disconnect(); }
        }
        throw new IOException("Redirecionamentos demais");
    }
}
