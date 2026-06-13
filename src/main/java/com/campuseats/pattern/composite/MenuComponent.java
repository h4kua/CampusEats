package com.campuseats.pattern.composite;

import java.math.BigDecimal;
import java.util.List;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 10 — COMPOSITE                                   ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Compose objects into tree structures to represent             ║
 * ║    part-whole hierarchies. Composite lets clients treat          ║
 * ║    individual objects and compositions of objects uniformly.     ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    A stall menu is naturally hierarchical: a menu has            ║
 * ║    categories, each category has individual items.               ║
 * ║    Without Composite, the JSP must check whether it is          ║
 * ║    rendering a category header or an item row. With Composite,  ║
 * ║    both nodes share the same MenuComponent interface — the view  ║
 * ║    just calls print() on whatever it receives.                   ║
 * ║                                                                  ║
 * ║  Tree structure:                                                 ║
 * ║    MenuCategoryGroup (root/composite)                           ║
 * ║    ├── MenuCategoryGroup "Makanan" (composite)                  ║
 * ║    │   ├── MenuLeaf "Nasi Goreng"  (leaf)                       ║
 * ║    │   └── MenuLeaf "Mie Goreng"   (leaf)                       ║
 * ║    └── MenuCategoryGroup "Minuman" (composite)                  ║
 * ║        └── MenuLeaf "Es Teh"       (leaf)                       ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <p>This is the <b>Component</b> interface implemented by both
 * {@link MenuLeaf} (individual item) and {@link MenuCategoryGroup} (category).</p>
 */
public interface MenuComponent {

    /** Name of this component (item name or category label). */
    String getName();

    /** Description text — empty string for category nodes. */
    String getDescription();

    /**
     * Price — for a leaf this is the item's price; for a composite this is
     * the sum of all child prices (useful for "category total" display).
     */
    BigDecimal getPrice();

    /** {@code true} for {@link MenuLeaf}; {@code false} for {@link MenuCategoryGroup}. */
    boolean isLeaf();

    /**
     * Returns child components. Empty list for leaves.
     * Returns an unmodifiable view for composites.
     */
    List<MenuComponent> getChildren();

    /**
     * Returns a formatted string representation for debugging / console output.
     * Composites indent their children.
     */
    String print(String indent);
}
