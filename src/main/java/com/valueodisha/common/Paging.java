package com.valueodisha.common;

import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;

/** Safe paging/sorting: sort fields come from a whitelist, never straight from the client. */
public final class Paging {
    private Paging() {}

    public static Pageable of(Integer page, Integer size, String sort, Set<String> allowed, Sort fallback) {
        int p = Math.max(0, page == null ? 0 : page);
        int s = Math.min(100, Math.max(1, size == null ? 20 : size));
        Sort order = fallback;
        if (sort != null && !sort.isBlank()) {
            String[] parts = sort.split(",");
            String field = parts[0].trim();
            if (allowed.contains(field)) {
                boolean desc = parts.length > 1 && "desc".equalsIgnoreCase(parts[1].trim());
                order = Sort.by(desc ? Sort.Direction.DESC : Sort.Direction.ASC, field);
            }
        }
        return PageRequest.of(p, s, order);
    }

    public static String like(String q) {
        return "%" + escape(q.trim().toLowerCase(Locale.ROOT)) + "%";
    }

    /** Escapes LIKE wildcards so user input is matched literally (use with escape char '\\'). */
    public static String escape(String s) {
        return s.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    public static List<String> splitList(String csv) {
        if (csv == null || csv.isBlank()) return List.of();
        return Arrays.stream(csv.split(",")).map(String::trim).filter(x -> !x.isEmpty()).toList();
    }
}
