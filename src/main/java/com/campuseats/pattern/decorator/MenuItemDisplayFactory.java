package com.campuseats.pattern.decorator;

import com.campuseats.model.MenuItem;

/**
 * DESIGN PATTERN 5 — DECORATOR  (Helper / Assembler)
 *
 * <p>Builds the correctly decorated {@link MenuItemDisplay} for a given
 * {@link MenuItem} by inspecting its dietary flags and stacking the
 * appropriate decorators. Callers never need to know which decorators exist.</p>
 *
 * <pre>
 *   // Usage example:
 *   MenuItemDisplay display = MenuItemDisplayFactory.build(menuItem);
 *   String label = display.getFullLabel();
 *   // → "Nasi Goreng [Veg] [Halal]"
 * </pre>
 */
public final class MenuItemDisplayFactory {

    private MenuItemDisplayFactory() {}

    /**
     * Wraps {@code item} in the appropriate chain of decorators based on its
     * dietary properties. The order is: Vegetarian → Halal → Spicy.
     *
     * @param item the raw domain model item
     * @return a fully decorated {@link MenuItemDisplay}
     */
    public static MenuItemDisplay build(MenuItem item) {
        MenuItemDisplay display = new BasicMenuItemDisplay(item);

        if (item.isVegetarian()) display = new VegetarianDecorator(display);
        if (item.isHalal())      display = new HalalDecorator(display);
        if (item.isSpicy())      display = new SpicyDecorator(display);

        return display;
    }
}
