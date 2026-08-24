import React, { useEffect, useMemo, useState } from 'react';
import { useAppSelector } from '../../store';
import { selectRightInventory } from '../../store/inventory';
import InventorySlot from './InventorySlot';
import { Items } from '../../store/items';
import { isSlotWithItem } from '../../helpers';
import CategoryIcon from '../utils/icons/CategoryIcon';

const ShopGrid: React.FC = () => {
  const inventory = useAppSelector(selectRightInventory);
  const [search, setSearch] = useState('');
  const [selectedCategory, setSelectedCategory] = useState<string | null>(null);

  useEffect(() => {
    setSelectedCategory(null);
  }, [inventory.id]);

  const categories = useMemo(() => {
    if (!inventory.categories) return [];

    const found = new Set<string>();

    inventory.items.forEach((item) => {
      if (isSlotWithItem(item) && item.category) found.add(item.category);
    });

    return Array.from(found);
  }, [inventory.items, inventory.categories]);

  const items = useMemo(() => {
    const query = search.trim().toLowerCase();

    return inventory.items.filter((item) => {
      if (selectedCategory) {
        if (!isSlotWithItem(item) || item.category !== selectedCategory) return false;
      }

      if (!query) return true;
      if (!isSlotWithItem(item)) return false;

      const label = (item.metadata?.label || Items[item.name]?.label || item.name || '').toLowerCase();

      return label.includes(query);
    });
  }, [inventory.items, search, selectedCategory]);

  return (
    <div className="shop-grid-wrapper">
      <div className="shop-header">
        <p className="inventory-panel-section-title">{inventory.label || 'Butikk'}</p>
        <input
          className="shop-search-input"
          type="text"
          placeholder="Søk"
          value={search}
          onChange={(event) => setSearch(event.target.value)}
        />
      </div>
      {categories.length > 0 && (
        <div className="shop-category-tabs">
          <button
            className={selectedCategory === null ? 'shop-category-tab-active' : ''}
            onClick={() => setSelectedCategory(null)}
          >
            <CategoryIcon />
            <span className="shop-category-tab-label">
              <span>Alle</span>
            </span>
          </button>
          {categories.map((category) => (
            <button
              key={category}
              className={selectedCategory === category ? 'shop-category-tab-active' : ''}
              onClick={() => setSelectedCategory(category)}
            >
              <CategoryIcon category={category} />
              <span className="shop-category-tab-label">
                <span>{category}</span>
              </span>
            </button>
          ))}
        </div>
      )}
      <div className="shop-grid">
        {items.map((item) => (
          <InventorySlot
            key={`shop-${inventory.id}-${item.slot}`}
            item={item}
            inventoryType={inventory.type}
            inventoryGroups={inventory.groups}
            inventoryId={inventory.id}
          />
        ))}
      </div>
    </div>
  );
};

export default ShopGrid;
