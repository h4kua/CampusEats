package com.campuseats.pattern.strategy;

import com.campuseats.model.MenuItem;

import java.util.List;
import java.util.stream.Collectors;

/**
 * DESIGN PATTERN 3 — STRATEGY  (Concrete Strategy)
 *
 * <p>Keeps only {@link MenuItem}s whose name or description contains
 * the given keyword (case-insensitive substring match).</p>
 */
public class KeywordFilterStrategy implements MenuFilterStrategy {

    private final String keyword;

    public KeywordFilterStrategy(String keyword) {
        this.keyword = keyword == null ? "" : keyword.trim().toLowerCase();
    }

    @Override
    public List<MenuItem> filter(List<MenuItem> items) {
        if (keyword.isBlank()) return items;
        return items.stream()
                    .filter(item ->
                        (item.getName()        != null && item.getName().toLowerCase().contains(keyword)) ||
                        (item.getDescription() != null && item.getDescription().toLowerCase().contains(keyword))
                    )
                    .collect(Collectors.toList());
    }

    @Override
    public String getName() { return "Keyword: \"" + keyword + "\""; }
}
