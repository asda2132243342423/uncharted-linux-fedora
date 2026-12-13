// SPDX-License-Identifier: GPL-2.0-or-later
package org.unchartedlinux.probe;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;

// Read the same fields as scripts/prepare.py without trusting offsets from storage.
final class CollectionInfo {
    static Map<String,String> parse(byte[] data) {
        ByteBuffer view = ByteBuffer.wrap(data).order(ByteOrder.LITTLE_ENDIAN);
        if (data.length < 20 || view.getInt(0) != 0x46535000) throw new IllegalArgumentException();
        int keys = view.getInt(8), values = view.getInt(12), count = view.getInt(16);
        if (count < 0 || count > 4096 || keys < 20 + count * 16 || values < keys ||
            values > data.length) throw new IllegalArgumentException();
        Map<String,String> result = new HashMap<>();
        for (int i = 0; i < count; i++) {
            int index = 20 + i * 16;
            int k = keys + (view.getShort(index) & 65535);
            int size = view.getInt(index + 4), offset = view.getInt(index + 12);
            if (k >= values || k < keys || offset < 0 || size < 0 ||
                offset > data.length - values - size) throw new IllegalArgumentException();
            int end = k;
            while (end < values && data[end] != 0) end++;
            if (end == values) throw new IllegalArgumentException();
            String key = new String(data, k, end-k, StandardCharsets.US_ASCII);
            if (!key.equals("TITLE") && !key.equals("TITLE_ID") && !key.equals("APP_VER")) continue;
            int v = values + offset;
            while (size > 0 && data[v+size-1] == 0) size--;
            result.put(key, new String(data, v, Math.min(size, 256), StandardCharsets.UTF_8));
        }
        return result;
    }
}
