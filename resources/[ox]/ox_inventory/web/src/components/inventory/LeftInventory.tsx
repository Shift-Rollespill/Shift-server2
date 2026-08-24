import InventoryGrid from './InventoryGrid';
import InventoryHotbarPanel from './InventoryHotbarPanel';
import { useAppSelector } from '../../store';
import { selectLeftInventory } from '../../store/inventory';

const LeftInventory: React.FC = () => {
  const leftInventory = useAppSelector(selectLeftInventory);

  return (
    <div className="inventory-panel-left-stack">
      <div className="inventory-panel inventory-panel-left">
        <InventoryHotbarPanel />
      </div>
      <div className="inventory-panel inventory-panel-left">
        <InventoryGrid inventory={leftInventory} isOwner />
      </div>
    </div>
  );
};

export default LeftInventory;
