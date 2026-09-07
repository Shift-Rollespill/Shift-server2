import { createSlice, PayloadAction } from '@reduxjs/toolkit';
import type { RootState } from '.';

type CartState = {
  // Keyed by the shop slot number; value is how many of that slot are in the cart.
  items: Record<number, number>;
};

const initialState: CartState = {
  items: {},
};

export const cartSlice = createSlice({
  name: 'cart',
  initialState,
  reducers: {
    addToCart: (state, action: PayloadAction<{ slot: number; count?: number; max?: number }>) => {
      const { slot, count = 1, max } = action.payload;
      const next = (state.items[slot] || 0) + count;

      state.items[slot] = max !== undefined ? Math.min(next, max) : next;
    },
    removeFromCart: (state, action: PayloadAction<{ slot: number; count?: number }>) => {
      const { slot, count = 1 } = action.payload;
      const next = (state.items[slot] || 0) - count;

      if (next <= 0) {
        delete state.items[slot];
      } else {
        state.items[slot] = next;
      }
    },
    // Sets the cart quantity to an exact value (rather than incrementing/decrementing) --
    // used by the quantity field's double-click-to-edit input.
    setCartCount: (state, action: PayloadAction<{ slot: number; count: number; max?: number }>) => {
      const { slot, count, max } = action.payload;
      const next = max !== undefined ? Math.min(count, max) : count;

      if (next <= 0) {
        delete state.items[slot];
      } else {
        state.items[slot] = next;
      }
    },
    clearCart: (state) => {
      state.items = {};
    },
  },
});

export const { addToCart, removeFromCart, setCartCount, clearCart } = cartSlice.actions;
export const selectCart = (state: RootState) => state.cart.items;

export default cartSlice.reducer;
