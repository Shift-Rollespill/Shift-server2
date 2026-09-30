import React, { useCallback, useRef } from 'react';
import { DragSource, Inventory, InventoryType, Slot, SlotWithItem } from '../../typings';
import { useDrag, useDragDropManager, useDrop } from 'react-dnd';
import { useAppDispatch, useAppSelector } from '../../store';
import WeightBar from '../utils/WeightBar';
import { onDrop } from '../../dnd/onDrop';
import { Items } from '../../store/items';
import { canCraftItem, canPurchaseItem, getItemUrl, isSlotWithItem } from '../../helpers';
import { onUse } from '../../dnd/onUse';
import { addToCart } from '../../store/cart';
import { selectItemAmount, selectRightInventory } from '../../store/inventory';
import { onCraft } from '../../dnd/onCraft';
import useNuiEvent from '../../hooks/useNuiEvent';
import { ItemsPayload } from '../../reducers/refreshSlots';
import { closeTooltip, openTooltip } from '../../store/tooltip';
import { openContextMenu } from '../../store/contextMenu';
import { useMergeRefs } from '@floating-ui/react';
import { fetchNui } from '../../utils/fetchNui';

interface SlotProps {
  inventoryId: Inventory['id'];
  inventoryType: Inventory['type'];
  inventoryGroups: Inventory['groups'];
  item: Slot;
  showHotkeyNumber?: boolean;
}

const InventorySlot: React.ForwardRefRenderFunction<HTMLDivElement, SlotProps> = (
  { item, inventoryId, inventoryType, inventoryGroups, showHotkeyNumber },
  ref
) => {
  const manager = useDragDropManager();
  const dispatch = useAppDispatch();
  const itemAmount = useAppSelector(selectItemAmount);
  const rightInventory = useAppSelector(selectRightInventory);
  const progress = useAppSelector((state) => state.inventory.magazineProgress);
  const loading = inventoryType === 'player' && progress?.active && progress.slots.includes(item.slot);
  const timerRef = useRef<number | null>(null);

  const canDrag = useCallback(() => {
    if (progress?.active) return false;
    return canPurchaseItem(item, { type: inventoryType, groups: inventoryGroups }) && canCraftItem(item, inventoryType);
  }, [item, inventoryType, inventoryGroups, progress?.active]);

  const [{ isDragging }, drag] = useDrag<DragSource, void, { isDragging: boolean }>(
    () => ({
      type: 'SLOT',
      collect: (monitor) => ({
        isDragging: monitor.isDragging(),
      }),
      item: () =>
        isSlotWithItem(item, inventoryType !== InventoryType.SHOP)
          ? {
              inventory: inventoryType,
              item: {
                name: item.name,
                slot: item.slot,
              },
              image: item?.name && `url(${getItemUrl(item) || 'none'}`,
            }
          : null,
      canDrag,
    }),
    [inventoryType, item, canDrag]
  );

  const [{ isOver }, drop] = useDrop<DragSource, void, { isOver: boolean }>(
    () => ({
      accept: 'SLOT',
      collect: (monitor) => ({
        isOver: monitor.isOver(),
      }),
      drop: (source) => {
        dispatch(closeTooltip());
        switch (source.inventory) {
          case InventoryType.SHOP: {
            // Shop items can't be dropped directly into an inventory slot — buying always
            // goes through the cart, which also holds the correct non-stackable-item logic
            // (the old direct-buy path charged for the full count but only granted one item).
            const shopItem = rightInventory.items[source.item.slot - 1];
            dispatch(addToCart({ slot: source.item.slot, max: isSlotWithItem(shopItem) ? shopItem.count : undefined }));
            break;
          }
          case InventoryType.CRAFTING:
            onCraft(source, { inventory: inventoryType, item: { slot: item.slot } });
            break;
          default:
            onDrop(source, { inventory: inventoryType, item: { slot: item.slot } });
            break;
        }
      },
      canDrop: (source) =>
        (source.item.slot !== item.slot || source.inventory !== inventoryType) &&
        inventoryType !== InventoryType.SHOP &&
        inventoryType !== InventoryType.CRAFTING,
    }),
    [inventoryType, item]
  );

  useNuiEvent('refreshSlots', (data: { items?: ItemsPayload | ItemsPayload[] }) => {
    if (!isDragging && !data.items) return;
    if (!Array.isArray(data.items)) return;

    const itemSlot = data.items.find(
      (dataItem) => dataItem.item.slot === item.slot && dataItem.inventory === inventoryId
    );

    if (!itemSlot) return;

    manager.dispatch({ type: 'dnd-core/END_DRAG' });
  });

  const connectRef = (element: HTMLDivElement) => drag(drop(element));

  const handleContext = (event: React.MouseEvent<HTMLDivElement>) => {
    event.preventDefault();
    if (!isSlotWithItem(item) || inventoryType === 'shop' || inventoryType === 'crafting') return;

    dispatch(closeTooltip());
    if (timerRef.current) {
      clearTimeout(timerRef.current);
      timerRef.current = null;
    }
    dispatch(openContextMenu({ item, inventory: inventoryType, coords: { x: event.clientX, y: event.clientY } }));
  };

  const handleClick = (event: React.MouseEvent<HTMLDivElement>) => {
    dispatch(closeTooltip());
    if (timerRef.current) clearTimeout(timerRef.current);
    if (inventoryType === 'shop') {
      if (
        event.shiftKey &&
        isSlotWithItem(item) &&
        canPurchaseItem(item, { type: inventoryType, groups: inventoryGroups })
      ) {
        dispatch(addToCart({ slot: item.slot, count: itemAmount > 0 ? itemAmount : 1, max: item.count }));
      }
    } else if (event.ctrlKey && isSlotWithItem(item) && inventoryType !== 'crafting') {
      onDrop({ item: item, inventory: inventoryType });
    } else if (event.altKey && isSlotWithItem(item) && inventoryType === 'player') {
      onUse(item);
    }
  };

  const refs = useMergeRefs([connectRef, ref]);
  const keyBackground = item.name === 'vehicle_key' && typeof item.metadata?.keyColor === 'string'
    ? item.metadata.keyColor === '#161616' ? '#2C9FE7' : item.metadata.keyColor
    : undefined;

  return (
    <div
      ref={refs}
      onContextMenu={handleContext}
      onClick={handleClick}
      className={loading ? 'inventory-slot inventory-slot-loading' : 'inventory-slot'}
      style={{
        filter:
          !canPurchaseItem(item, { type: inventoryType, groups: inventoryGroups }) || !canCraftItem(item, inventoryType)
            ? 'brightness(80%) grayscale(100%)'
            : undefined,
        opacity: isDragging ? 0.4 : 1.0,
        backgroundImage: keyBackground
          ? `url(${getItemUrl(item as SlotWithItem)}), linear-gradient(${keyBackground}38, ${keyBackground}38)`
          : `url(${item?.name ? getItemUrl(item as SlotWithItem) : 'none'}`,
        backgroundColor: keyBackground ? 'rgba(8, 12, 18, 0.74)' : undefined,
        backgroundSize: keyBackground ? '7vh 7vh, 100% 100%' : undefined,
        backgroundRepeat: keyBackground ? 'no-repeat, no-repeat' : undefined,
        backgroundPosition: keyBackground ? 'center, center' : undefined,
        border: isOver ? '1px dashed rgba(255,255,255,0.4)' : '',
      }}
    >
      {showHotkeyNumber && <div className="inventory-slot-hotkey-number">{item.slot}</div>}
      {item.name && Items[item.name]?.magazine && (
        <span className="magazine-ammo-count">{item.metadata?.ammo ?? 0}/{Items[item.name]?.capacity}</span>
      )}
      {loading && (
        <button className="magazine-item-progress" title={`${progress.label} – klikk for å avbryte`}
          aria-label="Avbryt lading" onClick={(event) => { event.stopPropagation(); void fetchNui('cancelMagazine'); }}>
          <svg viewBox="0 0 48 48" aria-hidden="true">
            <circle className="magazine-progress-track" cx="24" cy="24" r="20" />
            <circle className="magazine-progress-fill" cx="24" cy="24" r="20"
              style={{ animationDuration: `${progress.duration}ms` }} />
          </svg>
        </button>
      )}
      {isSlotWithItem(item) && (
        <div
          className="item-slot-wrapper"
          onMouseEnter={() => {
            timerRef.current = window.setTimeout(() => {
              dispatch(openTooltip({ item, inventoryType }));
            }, 500) as unknown as number;
          }}
          onMouseLeave={() => {
            dispatch(closeTooltip());
            if (timerRef.current) {
              clearTimeout(timerRef.current);
              timerRef.current = null;
            }
          }}
        >
          <div className="item-slot-header-wrapper">
            <div className="item-slot-info-wrapper">
              <p className="item-slot-count">
                {item.count ? (
                  <>
                    <span>{item.count.toLocaleString('en-us')}</span>
                    <small>x</small>
                  </>
                ) : (
                  ''
                )}
              </p>
              <p className="item-slot-weight">
                {item.weight > 0 ? (
                  item.weight >= 1000 ? (
                    <>
                      <span>
                        {(item.weight / 1000).toLocaleString('en-us', {
                          minimumFractionDigits: 2,
                        })}
                      </span>
                      <small>kg</small>
                    </>
                  ) : (
                    <>
                      <span>
                        {item.weight.toLocaleString('en-us', {
                          minimumFractionDigits: 0,
                        })}
                      </span>
                      <small>g</small>
                    </>
                  )
                ) : (
                  ''
                )}
              </p>
            </div>
          </div>
          <div>
            {inventoryType === 'shop' && item?.price !== undefined && (
              <>
                {item?.currency !== 'money' && item.currency !== 'black_money' && item.price > 0 && item.currency ? (
                  <div className="item-slot-currency-wrapper">
                    <img
                      src={item.currency ? getItemUrl(item.currency) : 'none'}
                      alt="item-image"
                      style={{
                        imageRendering: '-webkit-optimize-contrast',
                        height: 'auto',
                        width: '2vh',
                        backfaceVisibility: 'hidden',
                        transform: 'translateZ(0)',
                      }}
                    />
                    <p>{item.price.toLocaleString('en-us')}</p>
                  </div>
                ) : (
                  <>
                    {item.price > 0 && (
                      <div
                        className="item-slot-price-wrapper"
                        style={{ color: item.currency === 'money' || !item.currency ? '#2ECC71' : '#E74C3C' }}
                      >
                        <p>
                          {item.price.toLocaleString('en-us')} Kr
                        </p>
                      </div>
                    )}
                  </>
                )}
              </>
            )}
            <div className="inventory-slot-label-box">
              <div className="inventory-slot-label-text">
                {item.metadata?.label ? item.metadata.label : Items[item.name]?.label || item.name}
              </div>
            </div>
            {inventoryType !== 'shop' && item?.durability !== undefined && (
              <WeightBar percent={item.durability} durability />
            )}
          </div>
        </div>
      )}
    </div>
  );
};

export default React.memo(React.forwardRef(InventorySlot));
