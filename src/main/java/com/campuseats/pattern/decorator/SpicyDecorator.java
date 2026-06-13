package com.campuseats.pattern.decorator;

/**
 * DESIGN PATTERN 5 — DECORATOR  (Concrete Decorator)
 *
 * <p>Appends the Spicy badge to the display label.</p>
 */
public class SpicyDecorator extends MenuItemDecorator {

    public SpicyDecorator(MenuItemDisplay wrapped) {
        super(wrapped);
    }

    @Override
    public String getDietaryBadges() {
        return wrapped.getDietaryBadges() + " [Spicy]";
    }
}
