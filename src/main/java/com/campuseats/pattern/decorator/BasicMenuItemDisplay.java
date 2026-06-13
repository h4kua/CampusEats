package com.campuseats.pattern.decorator;

import com.campuseats.model.MenuItem;

/**
 * DESIGN PATTERN 5 — DECORATOR  (Concrete Component)
 *
 * <p>The base display wrapper for a {@link MenuItem}. Has no dietary badges yet;
 * badges are added dynamically by wrapping this object with Decorator instances.</p>
 */
public class BasicMenuItemDisplay implements MenuItemDisplay {

    private final MenuItem menuItem;

    public BasicMenuItemDisplay(MenuItem menuItem) {
        this.menuItem = menuItem;
    }

    @Override
    public String getDisplayName() {
        return menuItem.getName();
    }

    /** No extra badges at the base level. */
    @Override
    public String getDietaryBadges() {
        return "";
    }
}
