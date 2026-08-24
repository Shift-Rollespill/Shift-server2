import React, { useEffect, useMemo, useRef, useState } from 'react';
import { Inventory } from '../../typings';
import WeightBar from '../utils/WeightBar';
import InventorySlot from './InventorySlot';
import { getTotalWeight } from '../../helpers';
import { useAppSelector } from '../../store';
import { useIntersection } from '../../hooks/useIntersection';

const PAGE_SIZE = 30;

const getInventoryLabel = (inventory: Inventory) => {
  const haystack = `${inventory.type || ''} ${inventory.id || ''} ${inventory.label || ''}`.toLowerCase();

  if (inventory.type === 'player') return 'Lommer';
  if (haystack.includes('glove') || haystack.includes('hanskerom')) return 'Hanskerom';
  if (haystack.includes('drop') || haystack.includes('ground') || haystack.includes('bakke')) return 'Bakke';

  return inventory.label || 'Bakke';
};

const InventoryGrid: React.FC<{ inventory: Inventory; isOwner?: boolean }> = ({ inventory, isOwner }) => {
  const weight = useMemo(
    () => (inventory.maxWeight !== undefined ? Math.floor(getTotalWeight(inventory.items) * 1000) / 1000 : 0),
    [inventory.maxWeight, inventory.items]
  );
  const [page, setPage] = useState(0);
  const containerRef = useRef(null);
  const { ref, entry } = useIntersection({ threshold: 0.5 });
  const isBusy = useAppSelector((state) => state.inventory.isBusy);
  const inventoryLabel = useMemo(() => getInventoryLabel(inventory), [inventory.id, inventory.label, inventory.type]);
  // The owner's own pockets are shown separately from their hotbar panel above, so slots 1-5
  // (which back the hotbar) are excluded here to avoid showing the same items twice.
  const displayItems = useMemo(
    () => (isOwner ? inventory.items.filter((item) => item.slot > 5) : inventory.items),
    [inventory.items, isOwner]
  );

  useEffect(() => {
    if (entry && entry.isIntersecting) {
      setPage((prev) => ++prev);
    }
  }, [entry]);
  return (
    <>
      <div className="inventory-grid-wrapper" style={{ pointerEvents: isBusy ? 'none' : 'auto' }}>
        <div>
          {isOwner ? (
            <div className="inventory-panel-section-header">
              <p className="inventory-panel-section-title">{inventory.label || inventoryLabel}</p>
            </div>
          ) : (
            <div className="inventory-grid-header-wrapper">
              <p>{inventoryLabel}</p>
            </div>
          )}
          <WeightBar percent={inventory.maxWeight ? (weight / inventory.maxWeight) * 100 : 0} />
        </div>
        <div
          className={`inventory-grid-container ${inventory.type === 'player' ? 'inventory-grid-container-player' : ''} ${
            isOwner ? 'inventory-grid-container-owner' : ''
          }`}
          ref={containerRef}
        >
          <>
            {displayItems.slice(0, (page + 1) * PAGE_SIZE).map((item, index) => (
              <InventorySlot
                key={`${inventory.type}-${inventory.id}-${item.slot}`}
                item={item}
                ref={index === (page + 1) * PAGE_SIZE - 1 ? ref : null}
                inventoryType={inventory.type}
                inventoryGroups={inventory.groups}
                inventoryId={inventory.id}
              />
            ))}
          </>
        </div>
      </div>
    </>
  );
};

export default InventoryGrid;
