import React from 'react';
import { useAppSelector } from '../../store';
import { selectLeftInventory } from '../../store/inventory';
import InventorySlot from './InventorySlot';

const InventoryHotbarPanel: React.FC = () => {
  const leftInventory = useAppSelector(selectLeftInventory);
  const items = leftInventory.items.slice(0, 5);

  return (
    <div>
      <div className="inventory-panel-section-header">
        <p className="inventory-panel-section-title">Hotbar</p>
      </div>
      <div className="hotbar-panel-grid">
        {items.map((item) => (
          <InventorySlot
            key={`hotbar-panel-${leftInventory.id}-${item.slot}`}
            item={item}
            inventoryType={leftInventory.type}
            inventoryGroups={leftInventory.groups}
            inventoryId={leftInventory.id}
            showHotkeyNumber
          />
        ))}
      </div>
    </div>
  );
};

export default InventoryHotbarPanel;
