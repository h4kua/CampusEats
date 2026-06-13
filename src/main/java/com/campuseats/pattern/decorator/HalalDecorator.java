package com.campuseats.pattern.decorator;

/**
 * DESIGN PATTERN 5 — DECORATOR  (Concrete Decorator)
 *
 * <p>Appends the Halal badge to the display label.</p>
 */
public class HalalDecorator extends MenuItemDecorator {

    public HalalDecorator(MenuItemDisplay wrapped) {
        super(wrapped);
    }

    @Override
    public String getDietaryBadges() {
        return wrapped.getDietaryBadges() + " [Halal]";
    }
}
