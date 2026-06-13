package com.campuseats.pattern.strategy;

import com.campuseats.model.MenuItem;

import java.util.List;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 3 — STRATEGY                                     ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Define a family of algorithms, encapsulate each one, and      ║
 * ║    make them interchangeable. Strategy lets the algorithm vary    ║
 * ║    independently from clients that use it.                       ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    Menu browsing supports three independent filter criteria:      ║
 * ║    vegetarian-only, halal-only, and keyword search. Instead of   ║
 * ║    a single god-method with boolean flags, each criterion is its ║
 * ║    own Strategy. MenuService composes them at runtime based on   ║
 * ║    what the student actually requested.                           ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <p>This is the <b>Strategy</b> interface. Each implementation encapsulates
 * one filtering algorithm applied to a {@link List} of {@link MenuItem}s.</p>
 */
public interface MenuFilterStrategy {

    /**
     * Applies this filter to {@code items} and returns only those that match.
     *
     * @param items the full (or partially filtered) list of menu items
     * @return a new list containing only items that satisfy this strategy's criterion
     */
    List<MenuItem> filter(List<MenuItem> items);

    /** Human-readable name of this strategy — useful for logging and the presentation. */
    String getName();
}
