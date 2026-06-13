package com.campuseats.pattern.composite;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * DESIGN PATTERN 10 — COMPOSITE  (Composite)
 *
 * <p>Represents a category that contains multiple {@link MenuComponent}s —
 * either {@link MenuLeaf} items or nested sub-categories. Clients never
 * need to check whether they are working with a leaf or a composite;
 * the interface is identical.</p>
 *
 * <pre>
 *   MenuCategoryGroup root = new MenuCategoryGroup("All Menu");
 *   MenuCategoryGroup food = new MenuCategoryGroup("Makanan");
 *   food.add(new MenuLeaf(nasiGoreng));
 *   food.add(new MenuLeaf(mieGoreng));
 *   root.add(food);
 *
 *   MenuCategoryGroup drinks = new MenuCategoryGroup("Minuman");
 *   drinks.add(new MenuLeaf(esTeh));
 *   root.add(drinks);
 *
 *   System.out.println(root.print(""));
 * </pre>
 */
public class MenuCategoryGroup implements MenuComponent {

    private final String              name;
    private final List<MenuComponent> children = new ArrayList<>();

    public MenuCategoryGroup(String name) {
        this.name = name;
    }

    /** Adds a child component (leaf or another composite). */
    public void add(MenuComponent component) {
        children.add(component);
    }

    /** Removes a child component. */
    public void remove(MenuComponent component) {
        children.remove(component);
    }

    @Override public String  getName()        { return name; }
    @Override public String  getDescription() { return ""; }
    @Override public boolean isLeaf()         { return false; }
    @Override public List<MenuComponent> getChildren() { return List.copyOf(children); }

    /**
     * Price of a category = sum of all children's prices.
     * Useful for displaying "category subtotal" in a receipt view.
     */
    @Override
    public BigDecimal getPrice() {
        return children.stream()
                       .map(MenuComponent::getPrice)
                       .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    /** Returns the number of direct children. */
    public int childCount() { return children.size(); }

    @Override
    public String print(String indent) {
        StringBuilder sb = new StringBuilder();
        sb.append(indent).append("[Category] ").append(name)
          .append(" (").append(children.size()).append(" items)\n");
        for (MenuComponent child : children) {
            sb.append(child.print(indent + "  ")).append('\n');
        }
        return sb.toString().stripTrailing();
    }
}
