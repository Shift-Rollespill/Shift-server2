import { createSlice, PayloadAction } from '@reduxjs/toolkit';
import { SortingData } from '../typings';

const initialState: SortingData = {
  food: ['burger', 'water'],
  clothing: ['jacket', 'shoes'],
  tilted: true,
};

const sortingSlice = createSlice({
  name: 'sorting',
  initialState,
  reducers: {
    setSortingData: (state, action: PayloadAction<SortingData>) => {
      return action.payload;
    },
  },
});

export const { setSortingData } = sortingSlice.actions;
export default sortingSlice.reducer;
