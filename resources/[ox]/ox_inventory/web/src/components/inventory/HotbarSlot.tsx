import React from 'react';
import { getItemUrl, isSlotWithItem } from '../../helpers';
import { Items } from '../../store/items';
import WeightBar from '../utils/WeightBar';
import { Slot, SlotWithItem } from '../../typings';

const HotbarSlot: React.FC<{ item: Slot }> = ({ item }) => (
  <div
    className="hotbar-item-slot"
    style={{
      backgroundImage: `url(${item?.name ? getItemUrl(item as SlotWithItem) : 'none'}`,
    }}
  >
    <div className="inventory-slot-hotkey-number">{item.slot}</div>
    {isSlotWithItem(item) && (
      <div className="item-slot-wrapper">
        <div className="hotbar-slot-header-wrapper">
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
          <div className="inventory-slot-label-box">
            <div className="inventory-slot-label-text">
              {item.metadata?.label ? item.metadata.label : Items[item.name]?.label || item.name}
            </div>
          </div>
          {item?.durability !== undefined && <WeightBar percent={item.durability} durability />}
        </div>
      </div>
    )}
  </div>
);

export default HotbarSlot;
