package com.levymtmr.brasas;

import android.app.*;
import android.content.*;
import android.content.pm.*;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import java.io.*;
import java.util.Arrays;
import java.util.concurrent.Executors;
import java.util.concurrent.ExecutorService;
import org.json.JSONObject;

public final class Updater {
    private static final ExecutorService JOBS = Executors.newSingleThreadExecutor();
    private static AlertDialog visible;
    private final Activity activity;
    private final File apk;
    private final SharedPreferences prefs;
    private final PackageManager pm;
    private final String pkg;
    private final AlertDialog dialog;
    private volatile boolean closed;
    private int lastPercent = -1;
    private long lastBytes;

    public static void launch(Activity activity) {
        activity.runOnUiThread(() -> {
            if (activity.isDestroyed() || activity.isFinishing()) return;
            if (visible != null && visible.isShowing()) return;
            new Updater(activity).check();
        });
    }

    private Updater(Activity a) {
        activity = a;
        pkg = a.getPackageName();
        pm = a.getPackageManager();
        prefs = a.getSharedPreferences("updater", Context.MODE_PRIVATE);
        apk = new File(a.getFilesDir(), "brasas-update.apk");
        dialog = new AlertDialog.Builder(a, android.R.style.Theme_Material_Dialog_Alert)
            .setTitle("Atualizações · Tatical Ninjas")
            .setMessage("Consultando a versão publicada…")
            .setNegativeButton("Fechar", null)
            .setPositiveButton("Continuar", null).create();
        dialog.setOnDismissListener(d -> {
            closed = true;
            if (visible == dialog) visible = null;
        });
        visible = dialog;
        dialog.show();
        dialog.getButton(-1).setVisibility(android.view.View.GONE);
    }

    private void show(String text, String button, Runnable action) {
        activity.runOnUiThread(() -> {
            if (closed || activity.isFinishing() || activity.isDestroyed()) return;
            dialog.setMessage(text);
            android.widget.Button ok = dialog.getButton(-1);
            ok.setVisibility(action == null ? android.view.View.GONE : android.view.View.VISIBLE);
            ok.setText(button);
            ok.setOnClickListener(action == null ? null : view -> {
                ok.setVisibility(android.view.View.GONE);
                action.run();
            });
        });
    }

    private void check() {
        show("Consultando a versão publicada…", "", null);
        JOBS.execute(() -> {
            try {
                PackageInfo self = pm.getPackageInfo(pkg, 0);
                if (apk.exists()) {
                    try {
                        JSONObject cached = new JSONObject(prefs.getString("ready", ""));
                        validate(apk, cached);
                        ready(cached);
                        return;
                    } catch (Exception obsolete) { clear(); }
                }
                JSONObject info = new JSONObject(ReleaseFiles.manifest());
                String version = info.getString("version");
                ReleaseFiles.folder(version);
                if (info.getLong("code") <= code(self)) {
                    show("Você já está na versão mais recente (" + self.versionName + ").", "", null);
                    return;
                }
                show("Versão instalada  " + self.versionName + "\nNova versão  " + version +
                     "\n\nO jogo baixa e verifica o APK. O Android pede sua confirmação antes de instalar.",
                     "Baixar", () -> fetch(info));
            } catch (Exception e) {
                show("Não foi possível consultar o GitHub. Verifique sua conexão.", "Tentar de novo", this::check);
            }
        });
    }

    private void fetch(JSONObject info) {
        show("Preparando download…", "", null);
        lastPercent = -1;
        lastBytes = 0;
        JOBS.execute(() -> {
            File part = new File(activity.getFilesDir(), "brasas-part.apk");
            try {
                String version = info.getString("version");
                info.put("sha256", ReleaseFiles.checksum(version));
                ReleaseFiles.download(version, part, (bytes,total) -> {
                    if (closed) throw new InterruptedIOException();
                    int percent = total > 0 ? (int)(bytes * 100 / total) : -1;
                    if (percent == lastPercent && bytes - lastBytes < 524288) return;
                    lastBytes = bytes;
                    lastPercent = percent;
                    show("Baixando " + version + "…  " + (percent < 0 ? "" : percent + "%") +
                        "\n" + (bytes / 1048576) + " MB recebidos", "", null);
                });
                show("Verificando integridade e assinatura…", "", null);
                validate(part, info);
                if (closed) return;
                if (!part.renameTo(apk)) throw new IOException();
                prefs.edit().putString("ready", info.toString()).commit();
                ready(info);
            } catch (SecurityException e) {
                show("APK recusado. A integridade, a versão ou a assinatura não confere.", "Consultar", this::check);
            } catch (Exception e) {
                show("Download incompleto. Confira a conexão e o espaço disponível.", "Tentar de novo", this::check);
            } finally { part.delete(); }
        });
    }

    private static long code(PackageInfo p) {
        return Build.VERSION.SDK_INT >= 28 ? p.getLongVersionCode() : p.versionCode;
    }

    private void validate(File file, JSONObject info) throws Exception {
        if (!ReleaseFiles.hash(file).equals(info.getString("sha256"))) throw new SecurityException();
        int flags = Build.VERSION.SDK_INT >= 28 ? PackageManager.GET_SIGNING_CERTIFICATES : PackageManager.GET_SIGNATURES;
        PackageInfo candidate = pm.getPackageArchiveInfo(file.getPath(), flags);
        PackageInfo self = pm.getPackageInfo(pkg, flags);
        if (candidate == null || !pkg.equals(candidate.packageName) ||
            code(candidate) != info.getLong("code") || code(candidate) <= code(self) ||
            !info.getString("version").equals(candidate.versionName) ||
            candidate.applicationInfo.minSdkVersion > Build.VERSION.SDK_INT) throw new SecurityException();
        Signature[] installed = signatures(self);
        if (installed == null || installed.length == 0 || !Arrays.equals(installed, signatures(candidate)))
            throw new SecurityException();
    }

    private static Signature[] signatures(PackageInfo p) {
        return Build.VERSION.SDK_INT >= 28 ? p.signingInfo.getApkContentsSigners() : p.signatures;
    }

    private void clear() {
        apk.delete();
        prefs.edit().remove("ready").apply();
    }

    private void ready(JSONObject info) {
        show("Versão " + info.optString("version") + " verificada e pronta para instalar.\nSeu progresso será mantido.",
            "Instalar", () -> {
                show("Conferindo o arquivo…", "", null);
                JOBS.execute(() -> {
                    try {
                        validate(apk, info);
                        activity.runOnUiThread(() -> install(info));
                    } catch (Exception e) {
                        clear();
                        show("O arquivo mudou. Baixe novamente.", "Consultar", this::check);
                    }
                });
            });
    }

    private void install(JSONObject info) {
        if (closed || activity.isDestroyed() || activity.isFinishing()) return;
        if (Build.VERSION.SDK_INT >= 26 && !pm.canRequestPackageInstalls()) {
            show("O Android exige autorização para instalar a partir de Tatical Ninjas. Depois de autorizar, volte ao jogo e toque em Instalar.",
                "Abrir ajustes", () -> {
                    try {
                        activity.startActivity(new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                            Uri.parse("package:" + pkg)));
                        ready(info);
                    } catch (Exception e) {
                        show("A autorização não está disponível neste aparelho.", "", null);
                    }
                });
            return;
        }
        try {
            // The Godot Android export template supplies AndroidX FileProvider.
            Uri uri = (Uri) Class.forName("androidx.core.content.FileProvider")
                .getMethod("getUriForFile", Context.class, String.class, File.class)
                .invoke(null, activity, pkg + ".fileprovider", apk);
            Intent install = new Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            activity.startActivity(install);
            ready(info);
        } catch (Exception e) {
            show("Não foi possível abrir o instalador Android.", "Tentar de novo", () -> ready(info));
        }
    }
}
