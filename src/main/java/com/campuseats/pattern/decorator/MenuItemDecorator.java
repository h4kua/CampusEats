package com.campuseats.pattern.decorator;

/**
 * DESIGN PATTERN 5 — DECORATOR  (Abstract Decorator)
 *
 * <p>Wraps a {@link MenuItemDisplay} and delegates calls to it.
 * Concrete decorators extend this class and override {@link #getDietaryBadges()}
 * to append their specific badge text.</p>
 */
public abstract class MenuItemDecorator implements MenuItemDisplay {

    /** The wrapped component (could be a BasicMenuItemDisplay or another decorator). */
    protected final MenuItemDisplay wrapped;

    protected MenuItemDecorator(MenuItemDisplay wrapped) {
        this.wrapped = wrapped;
    }

    /** Delegates to the wrapped component — decorators never change the name. */
    @Override
    public String getDisplayName() {
        return wrapped.getDisplayName();
    }

    /**
     * Subclasses override this to append their badge to the already-accumulated
     * badges from the wrapped component.
     */
    @Override
    public String getDietaryBadges() {
        return wrapped.getDietaryBadges();
    }
}
