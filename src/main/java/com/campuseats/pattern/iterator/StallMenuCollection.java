package com.campuseats.pattern.iterator;

import com.campuseats.model.MenuItem;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.NoSuchElementException;

/**
 * DESIGN PATTERN 9 — ITERATOR  (Concrete Aggregate)
 *
 * <p>Wraps a stall's flat list of {@link MenuItem}s and produces
 * concrete {@link Iterator} implementations on demand.</p>
 *
 * <pre>
 *   StallMenuCollection menu = new StallMenuCollection(items);
 *
 *   // Iterate ALL items
 *   Iterator&lt;MenuItem&gt; all = menu.createIterator();
 *   while (all.hasNext()) { MenuItem item = all.next(); ... }
 *
 *   // Iterate only "Minuman" category
 *   Iterator&lt;MenuItem&gt; drinks = menu.createCategoryIterator("Minuman");
 *   while (drinks.hasNext()) { MenuItem drink = drinks.next(); ... }
 * </pre>
 */
public class StallMenuCollection implements MenuItemCollection {

    private final List<MenuItem> items;

    public StallMenuCollection(List<MenuItem> items) {
        this.items = items == null ? List.of() : List.copyOf(items);
    }

    /** Returns an iterator over all items in insertion order. */
    @Override
    public Iterator<MenuItem> createIterator() {
        return new AllMenuItemIterator(items);
    }

    /**
     * Returns an iterator that yields only items whose category equals
     * {@code category} (case-insensitive comparison).
     */
    @Override
    public Iterator<MenuItem> createCategoryIterator(String category) {
        return new CategoryMenuItemIterator(items, category);
    }

    @Override
    public int size() { return items.size(); }

    // ── Concrete Iterator 1: All items ───────────────────────────────────────

    /**
     * DESIGN PATTERN 9 — ITERATOR  (Concrete Iterator — all items)
     * Traverses every item in the collection sequentially.
     */
    private static final class AllMenuItemIterator implements Iterator<MenuItem> {

        private final List<MenuItem> items;
        private int position = 0;

        AllMenuItemIterator(List<MenuItem> items) {
            this.items = items;
        }

        @Override
        public boolean hasNext() {
            return position < items.size();
        }

        @Override
        public MenuItem next() {
            if (!hasNext()) throw new NoSuchElementException("No more menu items");
            return items.get(position++);
        }
    }

    // ── Concrete Iterator 2: Category-filtered items ─────────────────────────

    /**
     * DESIGN PATTERN 9 — ITERATOR  (Concrete Iterator — category filter)
     * Skips items that do not match the requested category, so callers
     * never need to know the underlying storage or filtering logic.
     */
    private static final class CategoryMenuItemIterator implements Iterator<MenuItem> {

        private final List<MenuItem> items;
        private final String         category;
        private int position = 0;

        CategoryMenuItemIterator(List<MenuItem> items, String category) {
            this.items    = items;
            this.category = category == null ? "" : category.trim().toLowerCase();
        }

        @Override
        public boolean hasNext() {
            // Advance to the next matching item (may skip several)
            while (position < items.size()) {
                String itemCat = items.get(position).getCategory();
                if (itemCat != null && itemCat.trim().equalsIgnoreCase(category)) {
                    return true;
                }
                position++;
            }
            return false;
        }

        @Override
        public MenuItem next() {
            if (!hasNext()) throw new NoSuchElementException("No more items in category: " + category);
            return items.get(position++);
        }
    }

    // ── Utility: collect all distinct categories in this collection ───────────

    /**
     * Returns an ordered list of all distinct category names present in the collection.
     * Useful for building category tabs or navigation in the view layer.
     */
    public List<String> getCategories() {
        List<String> cats = new ArrayList<>();
        for (MenuItem item : items) {
            String cat = item.getCategory();
            if (cat != null && !cat.isBlank() && !cats.contains(cat)) {
                cats.add(cat);
            }
        }
        return cats;
    }
}
