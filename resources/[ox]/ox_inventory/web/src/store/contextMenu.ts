import { createSlice, PayloadAction } from '@reduxjs/toolkit';
import { SlotWithItem } from '../typings';

interface ContextMenuState {
  coords: {
    x: number;
    y: number;
  } | null;
  item: SlotWithItem | null;
  inventory: string;
}

const initialState: ContextMenuState = {
  coords: null,
  item: null,
  inventory: 'player',
};

export const contextMenuSlice = createSlice({
  name: 'contextMenu',
  initialState,
  reducers: {
    openContextMenu(
      state,
      action: PayloadAction<{ item: SlotWithItem; inventory: string; coords: { x: number; y: number } }>
    ) {
      state.coords = action.payload.coords;
      state.item = action.payload.item;
      state.inventory = action.payload.inventory;
    },
    closeContextMenu(state) {
      state.coords = null;
    },
  },
});

export const { openContextMenu, closeContextMenu } = contextMenuSlice.actions;

export default contextMenuSlice.reducer;
