import React from 'react';
import { useDrop } from 'react-dnd';
import { DragSource, SlotWithItem } from '../../typings';
import { useAppDispatch, useAppSelector } from '../../store';
import { selectRightInventory } from '../../store/inventory';
import { addToCart, removeFromCart, clearCart, selectCart } from '../../store/cart';
import { Items } from '../../store/items';
import { getItemUrl, isSlotWithItem } from '../../helpers';
import { buyCart } from '../../thunks/buyCart';
import ShopIcon from '../utils/icons/ShopIcon';

const formatPrice = (currency: string | undefined, amount: number) => {
  if (!currency || currency === 'money' || currency === 'black_money') {
    return `${amount.toLocaleString('en-us')} Kr`;
  }

  return `${amount.toLocaleString('en-us')} ${Items[currency]?.label || currency}`;
};

const ShoppingCart: React.FC = () => {
  const dispatch = useAppDispatch();
  const cart = useAppSelector(selectCart);
  const rightInventory = useAppSelector(selectRightInventory);

  const lines = Object.entries(cart)
    .map(([slotKey, count]) => {
      const slot = Number(slotKey);
      const item = rightInventory.items[slot - 1];

      return isSlotWithItem(item) ? { slot, count, item } : null;
    })
    .filter((line): line is { slot: number; count: number; item: SlotWithItem } => line !== null);

  const totalsByCurrency = lines.reduce<Record<string, number>>((totals, line) => {
    const currency = line.item.currency || 'money';
    totals[currency] = (totals[currency] || 0) + (line.item.price || 0) * line.count;
    return totals;
  }, {});

  const [, drop] = useDrop<DragSource, void, unknown>(
    () => ({
      accept: 'SLOT',
      drop: (source) => {
        if (source.inventory !== 'shop') return;

        const item = rightInventory.items[source.item.slot - 1];

        dispatch(addToCart({ slot: source.item.slot, max: isSlotWithItem(item) ? item.count : undefined }));
      },
    }),
    [rightInventory]
  );

  const handlePay = (payment: 'money' | 'bank') => {
    if (lines.length === 0) return;

    dispatch(buyCart({ items: lines.map((line) => ({ fromSlot: line.slot, count: line.count })), payment }))
      .unwrap()
      .then(() => dispatch(clearCart()))
      .catch(() => {});
  };

  return (
    <div className="shop-cart">
      <div className="shop-cart-header">
        <p>Handlekurv</p>
      </div>
      <div className="shop-cart-list" ref={drop}>
        {lines.length === 0 ? (
          <div className="shop-cart-empty">
            <ShopIcon />
            <p>Dra en vare hit, eller hold Shift og klikk på den, for å legge den i handlekurven.</p>
          </div>
        ) : (
          lines.map((line) => (
            <div
              className="shop-cart-line"
              key={line.slot}
              onContextMenu={(event) => {
                event.preventDefault();
                if (!event.shiftKey) return;
                dispatch(removeFromCart({ slot: line.slot, count: line.count }));
              }}
            >
              <div className="shop-cart-line-image" style={{ backgroundImage: `url(${getItemUrl(line.item)})` }} />
              <div className="shop-cart-line-info">
                <p className="shop-cart-line-label">
                  {line.item.metadata?.label || Items[line.item.name]?.label || line.item.name}
                </p>
                <p className="shop-cart-line-price">{formatPrice(line.item.currency, line.item.price || 0)} / stk</p>
              </div>
              <div className="shop-cart-line-qty">
                <button onClick={() => dispatch(removeFromCart({ slot: line.slot }))}>-</button>
                <p>{line.count}</p>
                <button onClick={() => dispatch(addToCart({ slot: line.slot, max: line.item.count }))}>+</button>
              </div>
              <p className="shop-cart-line-total">
                {formatPrice(line.item.currency, (line.item.price || 0) * line.count)}
              </p>
            </div>
          ))
        )}
      </div>
      <div className="shop-cart-total">
        <p>Totalt</p>
        <p>
          {Object.entries(totalsByCurrency)
            .map(([currency, amount]) => formatPrice(currency, amount))
            .join(' + ') || '0 Kr'}
        </p>
      </div>
      <div className="shop-cart-pay-buttons">
        <button disabled={lines.length === 0} onClick={() => handlePay('money')}>
          Betal kontant
        </button>
        <button disabled={lines.length === 0} onClick={() => handlePay('bank')}>
          Betal bank
        </button>
      </div>
    </div>
  );
};

export default ShoppingCart;
