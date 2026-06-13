package com.campuseats.pattern.decorator;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 5 — DECORATOR                                    ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Attach additional responsibilities to an object dynamically.  ║
 * ║    Decorators provide a flexible alternative to subclassing for  ║
 * ║    extending functionality.                                      ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    A MenuItem can carry zero or more dietary badges              ║
 * ║    (Vegetarian, Halal, Spicy). Instead of baking boolean flags   ║
 * ║    into every display component, we wrap the base display with   ║
 * ║    lightweight Decorator objects that append the right badge.    ║
 * ║    The JSP simply calls getFullLabel() and renders whatever      ║
 * ║    badges have been stacked.                                     ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <p>This is the <b>Component</b> interface that both the concrete
 * component and all decorators implement.</p>
 */
public interface MenuItemDisplay {

    /** The plain display name of the menu item (e.g. "Nasi Goreng"). */
    String getDisplayName();

    /**
     * The accumulated dietary badge string appended by decorators
     * (e.g. " [Veg] [Halal]").
     */
    String getDietaryBadges();

    /** Convenience method: display name followed by all badges. */
    default String getFullLabel() {
        return getDisplayName() + getDietaryBadges();
    }
}
