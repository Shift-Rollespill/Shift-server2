import React from 'react';
import ShopGrid from './ShopGrid';
import ShoppingCart from './ShoppingCart';

const ShopView: React.FC = () => (
  <div className="shop-view">
    <ShopGrid />
    <ShoppingCart />
  </div>
);

export default ShopView;
