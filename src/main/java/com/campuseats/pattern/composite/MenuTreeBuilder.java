package com.campuseats.pattern.composite;

import com.campuseats.model.MenuItem;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * DESIGN PATTERN 10 — COMPOSITE  (Builder helper)
 *
 * <p>Converts a flat {@code List<MenuItem>} into a {@link MenuCategoryGroup}
 * tree (the Composite structure). The root node represents the whole stall
 * menu; each child is a category group containing {@link MenuLeaf} items.</p>
 *
 * <pre>
 *   List&lt;MenuItem&gt; items = menuService.getMenuByStall(stallId, ...);
 *   MenuCategoryGroup tree = MenuTreeBuilder.build("Nasi Corner", items);
 *   // Pass `tree` to JSP → iterate tree.getChildren() for categories
 *   // → iterate category.getChildren() for items within each category
 * </pre>
 */
public final class MenuTreeBuilder {

    private MenuTreeBuilder() {}

    /**
     * Builds the composite menu tree.
     *
     * @param stallName label for the root node
     * @param items     flat list of menu items (any order)
     * @return root {@link MenuCategoryGroup} whose children are per-category composites
     */
    public static MenuCategoryGroup build(String stallName, List<MenuItem> items) {
        MenuCategoryGroup root = new MenuCategoryGroup(stallName);

        // Group by category (preserve insertion order for consistent rendering)
        Map<String, MenuCategoryGroup> categoryMap = new LinkedHashMap<>();

        for (MenuItem item : items) {
            String cat = (item.getCategory() != null && !item.getCategory().isBlank())
                         ? item.getCategory()
                         : "Lainnya";

            categoryMap.computeIfAbsent(cat, MenuCategoryGroup::new)
                       .add(new MenuLeaf(item));
        }

        categoryMap.values().forEach(root::add);
        return root;
    }
}
