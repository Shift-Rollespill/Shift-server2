import InventoryGrid from './InventoryGrid';
import ShopView from './ShopView';
import { useAppSelector } from '../../store';
import { selectRightInventory } from '../../store/inventory';

const RightInventory: React.FC = () => {
  const rightInventory = useAppSelector(selectRightInventory);

  return (
    <div className="inventory-panel inventory-panel-right">
      {rightInventory.type === 'shop' ? <ShopView /> : <InventoryGrid inventory={rightInventory} />}
    </div>
  );
};

export default RightInventory;
