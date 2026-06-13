package com.campuseats.pattern.composite;

import com.campuseats.model.MenuItem;

import java.math.BigDecimal;
import java.util.List;

/**
 * DESIGN PATTERN 10 — COMPOSITE  (Leaf)
 *
 * <p>Represents a single {@link MenuItem}. Has no children.
 * Implements the full {@link MenuComponent} interface so callers
 * can treat it identically to a {@link MenuCategoryGroup}.</p>
 */
public class MenuLeaf implements MenuComponent {

    private final MenuItem menuItem;

    public MenuLeaf(MenuItem menuItem) {
        this.menuItem = menuItem;
    }

    /** Expose the underlying domain object when needed (e.g. for cart actions). */
    public MenuItem getMenuItem() { return menuItem; }

    @Override public String     getName()        { return menuItem.getName(); }
    @Override public String     getDescription() { return menuItem.getDescription() != null ? menuItem.getDescription() : ""; }
    @Override public BigDecimal getPrice()        { return menuItem.getPrice(); }
    @Override public boolean    isLeaf()          { return true; }
    @Override public List<MenuComponent> getChildren() { return List.of(); }

    @Override
    public String print(String indent) {
        return indent + "[Item] " + getName()
             + " — Rp " + getPrice()
             + (getDescription().isBlank() ? "" : " (" + getDescription() + ")");
    }
}
