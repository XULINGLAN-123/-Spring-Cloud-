package com.mymovie.util;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Ids {
    private Ids() {}

    public static List<Long> parseCsv(String csv) {
        if (csv == null) return Collections.emptyList();
        String s = csv.trim();
        if (s.isEmpty()) return Collections.emptyList();
        String[] parts = s.split(",");
        List<Long> out = new ArrayList<>();
        for (String p : parts) {
            if (p == null) continue;
            String t = p.trim();
            if (t.isEmpty()) continue;
            try {
                out.add(Long.parseLong(t));
            } catch (NumberFormatException ignored) {
            }
        }
        return out;
    }
}

