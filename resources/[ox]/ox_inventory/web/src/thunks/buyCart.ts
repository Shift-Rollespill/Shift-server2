import { createAsyncThunk } from '@reduxjs/toolkit';
import { fetchNui } from '../utils/fetchNui';

export const buyCart = createAsyncThunk(
  'inventory/buyCart',
  async (
    data: { items: { fromSlot: number; count: number }[]; payment: 'money' | 'bank' | 'business' },
    { rejectWithValue }
  ) => {
    try {
      const response = await fetchNui<boolean>('buyItems', data);

      if (response === false) {
        return rejectWithValue(response);
      }

      return response;
    } catch (error) {
      return rejectWithValue(false);
    }
  }
);
