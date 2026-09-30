import { create } from 'zustand';

export type VehicleHudStyle = 'circular' | 'linear';

interface SettingsStore {
  vehicleHudStyle: VehicleHudStyle;
  setVehicleHudStyle: (style: VehicleHudStyle) => void;
}

export const settingsStore = create<SettingsStore>((set) => ({
  vehicleHudStyle: 'circular',
  setVehicleHudStyle: (vehicleHudStyle) => set({ vehicleHudStyle }),
}));
