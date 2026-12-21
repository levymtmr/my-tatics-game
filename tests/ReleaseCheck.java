package com.levymtmr.brasas;

import java.io.File;

public class ReleaseCheck {
    public static void main(String[] args) throws Exception {
        for (String invalid : new String[]{"../latest","0x8x0","v0.7.0","https://example.com"}) {
            try {
                ReleaseFiles.folder(invalid);
                throw new AssertionError("invalid tag accepted");
            } catch (java.io.IOException expected) {}
        }
        String version = args[0];
        String manifest = ReleaseFiles.manifest();
        System.out.println(manifest);
        if (!manifest.contains("\"version\":\"" + version + "\"")) throw new AssertionError("stale version");
        String sha = ReleaseFiles.checksum(version);
        File file = new File(args[1]);
        ReleaseFiles.download(version, file, (n,total) -> {
            if (total > 0 && n > total) throw new AssertionError("progress");
        });
        if (!ReleaseFiles.hash(file).equals(sha)) throw new AssertionError("digest mismatch");
        System.out.println("Verified " + file.length() + " bytes, SHA-256 " + sha);
    }
}
