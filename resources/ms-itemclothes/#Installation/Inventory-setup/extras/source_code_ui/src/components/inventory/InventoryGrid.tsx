import React, { useEffect, useMemo, useRef, useState } from 'react';
import { Inventory } from '../../typings';
import InventorySlot from './InventorySlot';
import { getTotalWeight } from '../../helpers';
import { useAppSelector } from '../../store';
import { useIntersection } from '../../hooks/useIntersection';
import kg_icons from '../../assets/kg_icon.svg';
import InventoryControl from './InventoryControl';
import { Locale } from '../../store/locale';
import { fetchNui } from '../../utils/fetchNui';

const PAGE_SIZE = 30;
interface SortingData {
  food: string[];
  clothing: string[];
  tilted: boolean;
  [key: string]: any;
}
const InventoryGrid: React.FC<{ inventory: Inventory }> = ({ inventory }) => {
  const weight = useMemo(
    () => (inventory.maxWeight !== undefined ? Math.floor(getTotalWeight(inventory.items) * 1000) / 1000 : 0),
    [inventory.maxWeight, inventory.items]
  );

  const [page, setPage] = useState(0);
  const containerRef = useRef(null);
  const { ref, entry } = useIntersection({ threshold: 0.5 });
  const isBusy = useAppSelector((state) => state.inventory.isBusy);
  const [sortCategory, setSortCategory] = useState<'all' | 'food' | 'clothing' | 'weapon'>('all');
  const sortingData = useAppSelector((state) => state.sorting);
  const tiltedStyle = sortingData['tilted'];
  const [isLockedSlots, setIsLockedSlots] = useState<boolean | null>(null);

  useEffect(() => {
    const fetchClothingSlotLock = async () => {
      try {
        const response = await fetchNui<{ success: boolean; data?: any; error?: string }>('getIsClothSlotLocked');

        if (response.success) {
          const parsedData = typeof response.data === 'string' ? JSON.parse(response.data) : response.data;
          setIsLockedSlots(parsedData);
        } else {
          console.error('Error loading locked clothing:', response.error);
        }
      } catch (error) {
        console.error('FetchNUI error:', error);
      }
    };

    fetchClothingSlotLock();
  }, []);

  useEffect(() => {
    if (entry && entry.isIntersecting) {
      setPage((prev) => ++prev);
    }
  }, [entry]);

  // Determine if this is a player inventory to apply special layout
  const isPlayerInventory = inventory.type === 'player';

  // For player inventory, separate the main items from the special slots (last 12)
  const mainItems = isPlayerInventory ? inventory.items.slice(0, inventory.items.length - 14) : inventory.items;
  const sortedItems = useMemo(() => {
    return mainItems.map((item) => {
      if (sortCategory === 'weapon') {
        return item.name?.toUpperCase().startsWith('WEAPON') ? item : { slot: item.slot };
      }

      if (sortCategory === 'all') return item;

      // Only food or clothing will reach here
      const list = sortingData?.[sortCategory];

      if (list?.includes(item.name?.toLowerCase() ?? '')) {
        return item;
      }

      return { slot: item.slot };
    });
  }, [sortCategory, mainItems, sortingData]);

  const specialItems = isPlayerInventory ? inventory.items.slice(inventory.items.length - 14) : [];

  function SortingComponent() {
    return (
      <div className="sorting-buttons-wrapper">
        <div className="sorting-button sb-1" onClick={() => setSortCategory('all')}>
          ALL
        </div>
        <div className="sorting-button sb-1" onClick={() => setSortCategory('food')}>
          🍔
        </div>
        <div className="sorting-button sb-2" onClick={() => setSortCategory('clothing')}>
          👕
        </div>
        <div className="sorting-button sb-3" onClick={() => setSortCategory('weapon')}>
          🔫
        </div>
      </div>
    );
  }

  function InventoryHeader({ main }: { main: boolean }) {
    return (
      <div className="inventory-grid-header-wrapper">
        <div className="header-title">
          {main
            ? Locale.ui_title_main_inventory || 'Pockets'
            : inventory.type === 'newdrop'
            ? Locale.ui_title_secondary_inventory || 'Ground'
            : inventory.label}
        </div>
        {main && <SortingComponent />}
        {inventory.maxWeight && (
          <div className="inventory-weight-header-wrapper">
            <img style={{ width: '25px' }} src={kg_icons}></img>
            <div className="weight-texts">
              <p className="wt-curWeight">{weight / 1000}</p>
              <p className="wt-divider">/</p>
              <p className="wt-maxWeight">{inventory.maxWeight / 1000}</p>
            </div>
          </div>
        )}
      </div>
    );
  }

  function ClothingSlots() {
    return (
      <div className="player-special-slots-container">
        {specialItems.map((item, index) => (
          <InventorySlot
            key={`${inventory.type}-${inventory.id}-${item.slot}`}
            item={item}
            inventoryType={inventory.type}
            inventoryGroups={inventory.groups}
            inventoryId={inventory.id}
            clothingItemIndex={index}
            isLockedSlot={isLockedSlots}
          />
        ))}
      </div>
    );
  }
  function HotSlotHeader() {
    return (
      <div className="hotslot-header-wrapper">
        <div className="hotslot-header-texts">
          <p className="hsh-title">{Locale.ui_title_hotslots || 'Hotslots'}</p>
          <p className="hsh-description">
            {Locale.ui_description_hotslots || 'Press the corresponding number on your keyboard to use a slot.'}
          </p>
        </div>
      </div>
    );
  }

  return (
    <>
      <div
        className={'inventory-grid-wrapper ' + (tiltedStyle ? 'perspective-depth' : '')}
        style={{ pointerEvents: isBusy ? 'none' : 'auto' }}
      >
        {isPlayerInventory ? (
          <div className={'player-inventory-layout ' + (tiltedStyle ? 'perspective-depth' : '')}>
            <div className="clothing-control">
              <InventoryControl />
              <ClothingSlots />
            </div>
            <div className={'left-side-inventory ' + (tiltedStyle ? 'perspective-modifier' : '')}>
              <InventoryHeader main={true} />
              <div className={'inventory-grid-container2'} ref={containerRef}>
                {sortedItems.slice(5, 5 + (page + 1) * PAGE_SIZE).map((item, index) => (
                  <InventorySlot
                    key={`${inventory.type}-${inventory.id}-${item.slot}`}
                    item={item}
                    ref={index === (page + 1) * PAGE_SIZE - 1 ? ref : null}
                    inventoryType={inventory.type}
                    inventoryGroups={inventory.groups}
                    inventoryId={inventory.id}
                    clothingItemIndex={null}
                    isLockedSlot={null}
                  />
                ))}
              </div>
              <HotSlotHeader />
              <div className="inventory-grid-hotslots">
                {sortedItems.slice(0, 5).map((item, index) => (
                  <InventorySlot
                    key={`${inventory.type}-${inventory.id}-${item.slot}`}
                    item={item}
                    ref={index === (page + 1) * PAGE_SIZE - 1 ? ref : null}
                    inventoryType={inventory.type}
                    inventoryGroups={inventory.groups}
                    inventoryId={inventory.id}
                    clothingItemIndex={null}
                    isLockedSlot={null}
                  />
                ))}
              </div>
            </div>
          </div>
        ) : (
          <>
            <div className={'right-side-inventory ' + (tiltedStyle ? 'perspective-modifier-reverse' : '')}>
              <InventoryHeader main={false} />
              <div className={'inventory-grid-container'} ref={containerRef}>
                {mainItems.slice(0, (page + 1) * PAGE_SIZE).map((item, index) => (
                  <InventorySlot
                    key={`${inventory.type}-${inventory.id}-${item.slot}`}
                    item={item}
                    ref={index === (page + 1) * PAGE_SIZE - 1 ? ref : null}
                    inventoryType={inventory.type}
                    inventoryGroups={inventory.groups}
                    inventoryId={inventory.id}
                    clothingItemIndex={null}
                    isLockedSlot={null}
                  />
                ))}
              </div>
            </div>
          </>
        )}
      </div>
    </>
  );
};

export default InventoryGrid;
