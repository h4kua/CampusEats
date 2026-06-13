package com.campuseats.pattern.strategy;

import com.campuseats.model.MenuItem;

import java.util.ArrayList;
import java.util.List;

/**
 * DESIGN PATTERN 3 — STRATEGY  (Composite Strategy)
 *
 * <p>Chains multiple {@link MenuFilterStrategy} instances: the result of
 * each strategy is fed as input to the next. Combines vegetarian, halal,
 * and keyword filters in a single pass without any conditional flag soup.</p>
 *
 * <pre>
 *   // Usage example:
 *   CompositeFilterStrategy composite = new CompositeFilterStrategy()
 *       .add(new VegetarianFilterStrategy())
 *       .add(new KeywordFilterStrategy("nasi"));
 *   List&lt;MenuItem&gt; result = composite.filter(allItems);
 * </pre>
 */
public class CompositeFilterStrategy implements MenuFilterStrategy {

    private final List<MenuFilterStrategy> strategies = new ArrayList<>();

    /** Adds a strategy to the chain; returns {@code this} for fluent chaining. */
    public CompositeFilterStrategy add(MenuFilterStrategy strategy) {
        strategies.add(strategy);
        return this;
    }

    /** Returns {@code true} if at least one strategy was added. */
    public boolean hasStrategies() {
        return !strategies.isEmpty();
    }

    @Override
    public List<MenuItem> filter(List<MenuItem> items) {
        List<MenuItem> result = items;
        for (MenuFilterStrategy strategy : strategies) {
            result = strategy.filter(result);
        }
        return result;
    }

    @Override
    public String getName() {
        if (strategies.isEmpty()) return "No Filter";
        StringBuilder sb = new StringBuilder("Composite[");
        for (int i = 0; i < strategies.size(); i++) {
            if (i > 0) sb.append(" + ");
            sb.append(strategies.get(i).getName());
        }
        return sb.append(']').toString();
    }
}
