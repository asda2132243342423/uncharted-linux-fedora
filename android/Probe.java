// SPDX-License-Identifier: GPL-2.0-or-later
package org.unchartedlinux.probe;

import android.app.Activity;
import android.content.Intent;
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
    private TextView gpu, files;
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
        column.setPadding(pad, pad*2, pad, pad*2);
        scroll.addView(column);
        setContentView(scroll);
        line("ANDROID   /   TECHNIKTEST", 14, 0xffffc464);
        line("Uncharted", 36, 0xffeff3f6).setTypeface(Typeface.SERIF, Typeface.BOLD);
        line("Dieser Build prüft Grafik und Spieldaten lokal. Er kann die Spiele noch nicht starten.", 17, 0xffeff3f6);
        line(Build.MODEL + "  ·  Android " + Build.VERSION.RELEASE + "\n" +
            String.join(", ", Build.SUPPORTED_ABIS), 16, 0xffb7cad9);
        line("VULKAN", 14, 0xffffc464);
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
        line("SAMMLUNG", 14, 0xffffc464);
        files = line("Optional kannst du den entpackten Ordner mit eboot.bin prüfen.", 16, 0xffb7cad9);
        Button pick = new Button(this);
        pick.setText("Ordner prüfen");
        pick.setTextColor(0xff101c26);
        pick.setBackgroundColor(0xffffc464);
        pick.setOnClickListener(v -> startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
            .putExtra(Intent.EXTRA_LOCAL_ONLY, true), 1));
        column.addView(pick);
    }

    private Map<String,String> list(Uri tree, String parent) throws IOException {
        Map<String,String> names = new HashMap<>();
        Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, parent);
        String[] columns = {Document.COLUMN_DISPLAY_NAME, Document.COLUMN_DOCUMENT_ID};
        try (Cursor cursor = getContentResolver().query(children, columns, null, null, null)) {
            if (cursor == null) throw new IOException();
            while (cursor.moveToNext()) names.put(cursor.getString(0), cursor.getString(1));
        }
        return names;
    }

    private String inspect(Uri tree) throws IOException {
        Map<String,String> names = list(tree, DocumentsContract.getTreeDocumentId(tree));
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
        files.setText("Ordner wird geprüft …");
        worker.execute(() -> {
            try {
                String result = inspect(data.getData());
                runOnUiThread(() -> files.setText(result));
            } catch (IOException | RuntimeException e) {
                runOnUiThread(() -> files.setText("Ordner oder Metadaten konnten nicht gelesen werden."));
            }
        });
    }
    @Override protected void onDestroy() {
        worker.shutdownNow();
        super.onDestroy();
    }
}
