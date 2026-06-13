package com.campuseats.pattern.iterator;

import com.campuseats.model.MenuItem;

import java.util.Iterator;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 9 — ITERATOR                                     ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Provide a way to access the elements of an aggregate object   ║
 * ║    sequentially without exposing its underlying representation.  ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    A stall's menu contains items spread across multiple          ║
 * ║    categories. Clients can iterate over ALL items or over just   ║
 * ║    one specific category — without knowing the internal          ║
 * ║    storage structure (ArrayList, Map, DB result set, etc.).      ║
 * ║    Adding new iteration strategies requires no change here.      ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <p>This is the <b>Aggregate (Collection)</b> interface. Concrete
 * collections implement it to create appropriate iterators.</p>
 */
public interface MenuItemCollection {

    /** Creates an iterator that traverses ALL available menu items. */
    Iterator<MenuItem> createIterator();

    /**
     * Creates an iterator that traverses only items in the given category.
     *
     * @param category category string (e.g. "Makanan", "Minuman") — case-insensitive
     */
    Iterator<MenuItem> createCategoryIterator(String category);

    /** Returns the total number of items in this collection. */
    int size();
}
