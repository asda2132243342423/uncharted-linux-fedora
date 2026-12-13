// SPDX-License-Identifier: GPL-2.0-or-later
package org.unchartedlinux.probe;

import android.app.Activity;
import android.content.Intent;
import android.content.SharedPreferences;
import android.view.View;
import android.text.format.Formatter;
import android.database.Cursor;
import android.graphics.Typeface;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.provider.DocumentsContract;
import android.provider.DocumentsContract.Document;
import android.widget.*;
import java.io.*;
import java.util.*;
import java.util.concurrent.*;

public final class Probe extends Activity {
    private final ExecutorService worker = Executors.newSingleThreadExecutor();
    private LinearLayout column;
    private TextView gpu, files, usage;
    private Button pick, forget, measure;
    private SharedPreferences prefs;
    private Uri selected;
    private static final int READ = Intent.FLAG_GRANT_READ_URI_PERMISSION;
    private static native String runVulkan();

    private TextView line(String value, int size, int color) {
        TextView view = new TextView(this);
        view.setText(value);
        view.setTextSize(size);
        view.setTextColor(color);
        view.setPadding(0, 20, 0, 20);
        column.addView(view);
        return view;
    }

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(0xff101c26);
        column = new LinearLayout(this);
        column.setOrientation(LinearLayout.VERTICAL);
        int pad = (int)(24 * getResources().getDisplayMetrics().density);
        column.setPadding(pad, pad, pad, pad);
        if (Build.VERSION.SDK_INT >= 30) {
            scroll.setOnApplyWindowInsetsListener((view, insets) -> {
                android.graphics.Insets bars = insets.getInsets(android.view.WindowInsets.Type.systemBars()
                    | android.view.WindowInsets.Type.displayCutout());
                view.setPadding(bars.left, bars.top, bars.right, bars.bottom);
                return insets;
            });
        }
        prefs = getPreferences(MODE_PRIVATE);
        scroll.addView(column);
        setContentView(scroll);
        line("ANDROID    /    VORSCHAU  0.2", 14, 0xffffc464);
        line("Uncharted", 36, 0xffeff3f6).setTypeface(Typeface.SERIF, Typeface.BOLD);
        line("Lokale Prüfung von Sammlung und Grafik. Spiele lassen sich noch nicht starten.", 16, 0xffb7cad9);
        line("SAMMLUNG", 14, 0xffffc464);
        files = line("Wähle den entpackten Ordner mit eboot.bin. Die App liest die Dateien am Speicherort und legt keine Kopie an.", 16, 0xffeff3f6);
        pick = button("Ordner auswählen", true);
        pick.setOnClickListener(v -> {
            try {
                startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
                    .addFlags(READ | Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
                    .putExtra(Intent.EXTRA_LOCAL_ONLY, true), 1);
            } catch (android.content.ActivityNotFoundException e) {
                files.setText("Keine System-App zur Ordnerauswahl gefunden.");
            }
        });
        usage = line("", 15, 0xffb7cad9);
        measure = button("Speicherbedarf ermitteln", false);
        measure.setOnClickListener(v -> measureFolder());
        forget = button("Verknüpfung entfernen", false);
        forget.setOnClickListener(v -> {
            release(selected);
            prefs.edit().remove("tree").apply();
            selected = null;
            files.setText("Ordner getrennt. Alle Dateien sind unverändert.");
            usage.setText("");
            controls(false);
        });
        controls(false);
        line("GERÄT UND GRAFIK", 14, 0xffffc464);
        line(Build.MODEL + "  ·  Android " + Build.VERSION.RELEASE + "\n" +
            String.join(", ", Build.SUPPORTED_ABIS), 16, 0xffb7cad9);
        gpu = line("GPU wird geprüft …", 17, 0xffeff3f6);
        worker.execute(() -> {
            try {
                System.loadLibrary("check");
                String result = runVulkan();
                runOnUiThread(() -> gpu.setText(result));
            } catch (UnsatisfiedLinkError e) {
                runOnUiThread(() -> gpu.setText("Vulkan-Bibliothek nicht verfügbar."));
            }
        });
        String saved = prefs.getString("tree", null);
        if (saved != null) {
            selected = Uri.parse(saved);
            load(selected, false);
        }
    }

    private Button button(String text, boolean primary) {
        Button b = new Button(this);
        b.setAllCaps(false);
        b.setText(text);
        b.setTextColor(primary ? 0xff101c26 : 0xffeff3f6);
        b.setBackgroundColor(primary ? 0xffffc464 : 0xff1d3644);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-1, -2);
        params.topMargin = (int)(8 * getResources().getDisplayMetrics().density);
        column.addView(b, params);
        return b;
    }

    private void controls(boolean busy) {
        pick.setEnabled(!busy);
        pick.setText(selected == null ? "Ordner auswählen" : "Ordner wechseln");
        measure.setEnabled(!busy);
        forget.setEnabled(!busy);
        int visibility = selected == null ? View.GONE : View.VISIBLE;
        measure.setVisibility(visibility);
        forget.setVisibility(visibility);
    }

    private void release(Uri tree) {
        if (tree == null) return;
        try {
            getContentResolver().releasePersistableUriPermission(tree, READ);
        } catch (SecurityException ignored) {
            // Access was already revoked or the provider only granted temporary access.
        }
    }

    private void load(Uri tree, boolean remember) {
        controls(true);
        String previous = files.getText().toString();
        files.setText("Ordner wird geprüft …");
        worker.execute(() -> {
            try {
                String result = inspect(tree);
                runOnUiThread(() -> {
                    if (isDestroyed() || isFinishing()) return;
                    usage.setText("");
                    if (remember) {
                        try {
                            getContentResolver().takePersistableUriPermission(tree, READ);
                            prefs.edit().putString("tree", tree.toString()).apply();
                        } catch (SecurityException e) {
                            prefs.edit().remove("tree").apply();
                            usage.setText("Nur für diese Sitzung verfügbar.");
                        }
                        if (!tree.equals(selected)) release(selected);
                    }
                    selected = tree;
                    files.setText(result);
                    controls(false);
                });
            } catch (IOException | RuntimeException e) {
                runOnUiThread(() -> {
                    files.setText(remember ? previous : "Gespeicherter Ordner nicht erreichbar.");
                    usage.setText("Bitte einen lesbaren Ordner mit eboot.bin wählen.");
                    controls(false);
                });
            }
        });
    }

    // Only query directory entries. Never read the game archives to estimate size.
    private void measureFolder() {
        Uri tree = selected;
        controls(true);
        usage.setText("Ermittle Dateigrößen …");
        worker.execute(() -> {
            ArrayDeque<String> pending = new ArrayDeque<>();
            Set<String> seen = new HashSet<>();
            pending.add(DocumentsContract.getTreeDocumentId(tree));
            long total = 0, count = 0, unknown = 0;
            String[] columns = {Document.COLUMN_DOCUMENT_ID, Document.COLUMN_MIME_TYPE, Document.COLUMN_SIZE};
            try {
                while (!pending.isEmpty()) {
                    if (Thread.currentThread().isInterrupted()) return;
                    String parent = pending.remove();
                    if (!seen.add(parent)) continue;
                    Uri uri = DocumentsContract.buildChildDocumentsUriUsingTree(tree, parent);
                    try (Cursor cursor = getContentResolver().query(uri, columns, null, null, null)) {
                        if (cursor == null) throw new IOException();
                        while (cursor.moveToNext()) {
                            if (Document.MIME_TYPE_DIR.equals(cursor.getString(1))) {
                                pending.add(cursor.getString(0));
                            } else {
                                count++;
                                if (cursor.isNull(2) || cursor.getLong(2) < 0) unknown++;
                                else total = Math.addExact(total, cursor.getLong(2));
                            }
                        }
                    }
                }
                String result = (unknown == 0 ? "" : "Mindestens ") + Formatter.formatFileSize(this, total)
                    + "  ·  " + count + " Dateien";
                runOnUiThread(() -> { usage.setText(result); controls(false); });
            } catch (IOException | RuntimeException e) {
                runOnUiThread(() -> { usage.setText("Größe nicht verfügbar."); controls(false); });
            }
        });
    }

    private Map<String,String> list(Uri tree, String parent) throws IOException {
        Map<String,String> names = new HashMap<>();
        Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, parent);
        String[] columns = {Document.COLUMN_DISPLAY_NAME, Document.COLUMN_DOCUMENT_ID, Document.COLUMN_MIME_TYPE};
        try (Cursor cursor = getContentResolver().query(children, columns, null, null, null)) {
            if (cursor == null) throw new IOException();
            while (cursor.moveToNext()) {
                String name = cursor.getString(0);
                if (name == null) continue;
                if (Document.MIME_TYPE_DIR.equals(cursor.getString(2)) == "sce_sys".equals(name))
                    names.put(name, cursor.getString(1));
            }
        }
        return names;
    }

    private String inspect(Uri tree) throws IOException {
        Map<String,String> names = list(tree, DocumentsContract.getTreeDocumentId(tree));
        if (!names.containsKey("eboot.bin")) throw new IOException();
        StringBuilder text = new StringBuilder();
        for (String file : new String[]{"eboot.bin", "big2-ps4_Shipping.elf", "big3-ps4_Shipping.elf"})
            text.append(names.containsKey(file) ? "✓  " : "Fehlt  ").append(file).append("\n");
        if (!names.containsKey("sce_sys")) return text + "sce_sys fehlt";
        String sfo = list(tree, names.get("sce_sys")).get("param.sfo");
        if (sfo == null) return text + "param.sfo fehlt";
        try (InputStream input = getContentResolver().openInputStream(
                DocumentsContract.buildDocumentUriUsingTree(tree, sfo))) {
            if (input == null) throw new IOException();
            ByteArrayOutputStream data = new ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            for (int n; (n = input.read(buf)) != -1;) {
                if (data.size() + n > 1048576) throw new IOException();
                data.write(buf, 0, n);
            }
            Map<String,String> values = CollectionInfo.parse(data.toByteArray());
            return values.getOrDefault("TITLE", "?") + "\n" + values.getOrDefault("TITLE_ID", "?") +
                "  ·  " + values.getOrDefault("APP_VER", "?") + "\n\n" + text;
        }
    }

    @Override protected void onActivityResult(int request, int code, Intent data) {
        super.onActivityResult(request, code, data);
        if (request != 1 || code != RESULT_OK || data == null || data.getData() == null) return;
        load(data.getData(), true);
    }
    @Override protected void onDestroy() {
        worker.shutdownNow();
        super.onDestroy();
    }
}
