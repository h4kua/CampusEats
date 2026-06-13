package com.campuseats.pattern.builder;

import com.campuseats.model.MenuItem;

import java.math.BigDecimal;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 8 — BUILDER                                      ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Separate the construction of a complex object from its        ║
 * ║    representation, so that the same construction process can     ║
 * ║    create different representations.                             ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    MenuItem has 9 fields; without a Builder, OperatorService     ║
 * ║    sets them via error-prone sequential setters. The Builder     ║
 * ║    provides a fluent, readable construction API with validation  ║
 * ║    in the build() step.                                          ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <pre>
 *   // Usage example:
 *   MenuItem item = new MenuItemBuilder()
 *       .stallId(3)
 *       .name("Nasi Goreng Special")
 *       .description("Nasi goreng dengan telur dan ayam")
 *       .price(new BigDecimal("18000"))
 *       .category("Makanan")
 *       .halal(true)
 *       .spicy(true)
 *       .build();
 * </pre>
 */
public class MenuItemBuilder {

    // Required fields
    private int        stallId;
    private String     name;
    private BigDecimal price;

    // Optional fields with sensible defaults
    private String  description = "";
    private String  category    = "Lainnya";
    private boolean vegetarian  = false;
    private boolean halal       = false;
    private boolean spicy       = false;
    private boolean available   = true;

    // ── Fluent setters ────────────────────────────────────────────────────────

    public MenuItemBuilder stallId(int stallId) {
        this.stallId = stallId;
        return this;
    }

    public MenuItemBuilder name(String name) {
        this.name = name;
        return this;
    }

    public MenuItemBuilder description(String description) {
        this.description = description == null ? "" : description;
        return this;
    }

    public MenuItemBuilder price(BigDecimal price) {
        this.price = price;
        return this;
    }

    public MenuItemBuilder category(String category) {
        this.category = category == null ? "Lainnya" : category;
        return this;
    }

    public MenuItemBuilder vegetarian(boolean vegetarian) {
        this.vegetarian = vegetarian;
        return this;
    }

    public MenuItemBuilder halal(boolean halal) {
        this.halal = halal;
        return this;
    }

    public MenuItemBuilder spicy(boolean spicy) {
        this.spicy = spicy;
        return this;
    }

    public MenuItemBuilder available(boolean available) {
        this.available = available;
        return this;
    }

    // ── Build ─────────────────────────────────────────────────────────────────

    /**
     * Validates mandatory fields and constructs the {@link MenuItem}.
     *
     * @throws IllegalStateException if any required field is missing or invalid
     */
    public MenuItem build() {
        if (stallId <= 0)              throw new IllegalStateException("stallId must be positive");
        if (name == null || name.isBlank()) throw new IllegalStateException("name is required");
        if (price == null || price.compareTo(BigDecimal.ZERO) < 0)
                                       throw new IllegalStateException("price must be non-negative");

        MenuItem item = new MenuItem();
        item.setStallId(stallId);
        item.setName(name.trim());
        item.setDescription(description);
        item.setPrice(price);
        item.setCategory(category);
        item.setVegetarian(vegetarian);
        item.setHalal(halal);
        item.setSpicy(spicy);
        item.setAvailable(available);
        return item;
    }
}
