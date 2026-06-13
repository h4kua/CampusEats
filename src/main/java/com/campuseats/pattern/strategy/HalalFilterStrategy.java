package com.campuseats.pattern.strategy;

import com.campuseats.model.MenuItem;

import java.util.List;
import java.util.stream.Collectors;

/**
 * DESIGN PATTERN 3 — STRATEGY  (Concrete Strategy)
 *
 * <p>Keeps only {@link MenuItem}s that are marked as halal.</p>
 */
public class HalalFilterStrategy implements MenuFilterStrategy {

    @Override
    public List<MenuItem> filter(List<MenuItem> items) {
        return items.stream()
                    .filter(MenuItem::isHalal)
                    .collect(Collectors.toList());
    }

    @Override
    public String getName() { return "Halal Only"; }
}
