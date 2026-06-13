package com.campuseats.pattern.decorator;

/**
 * DESIGN PATTERN 5 — DECORATOR  (Concrete Decorator)
 *
 * <p>Appends the Vegetarian badge to the display label.</p>
 */
public class VegetarianDecorator extends MenuItemDecorator {

    public VegetarianDecorator(MenuItemDisplay wrapped) {
        super(wrapped);
    }

    @Override
    public String getDietaryBadges() {
        return wrapped.getDietaryBadges() + " [Veg]";
    }
}
