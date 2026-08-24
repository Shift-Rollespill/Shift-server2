import React from 'react';
import { useAppDispatch, useAppSelector } from '../../store';
import { selectItemAmount, setItemAmount } from '../../store/inventory';
import SlideUp from '../utils/transitions/SlideUp';

const InventoryAmount: React.FC<{ visible: boolean }> = ({ visible }) => {
  const itemAmount = useAppSelector(selectItemAmount);
  const dispatch = useAppDispatch();

  const handleAmountChange = (event: React.ChangeEvent<HTMLInputElement>) => {
    const amount = parseInt(event.target.value, 10);

    dispatch(setItemAmount(Number.isNaN(amount) ? 0 : Math.max(0, amount)));
  };

  return (
    <SlideUp in={visible}>
      <div className="inventory-amount-wrapper">
        <input
          type="number"
          min={0}
          value={itemAmount}
          placeholder="Amount"
          onChange={handleAmountChange}
          onClick={(event) => event.stopPropagation()}
          onKeyDown={(event) => event.stopPropagation()}
        />
      </div>
    </SlideUp>
  );
};

export default InventoryAmount;
