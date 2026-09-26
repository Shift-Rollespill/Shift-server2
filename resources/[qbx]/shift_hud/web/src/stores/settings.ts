import { create } from "zustand";

export type PlayerStatusIndicator =
  | "square"
  | "bar"
  | "circle"
  | "segmented"
  | "segmented-bar"
  | "ring";

export type VehicleHudStyle =
  | "bars"
  | "speedometer"
  | "speedometer-column"
  | "circular"
  | "linear";

export interface HudStyleAvailability {
  player: Partial<Record<PlayerStatusIndicator, boolean>>;
  vehicle: Partial<Record<VehicleHudStyle, boolean>>;
}

export type PlayerHudPosition =
  | "bottom-left"
  | "top-left"
  | "top-right"
  | "bottom-center";

interface SettingsStore {
  hudDisabled: boolean;
  cinematicBarsHeight: number;
  playerStatusIndicator: PlayerStatusIndicator;
  playerHudPosition: PlayerHudPosition;
  vehicleHudStyle: VehicleHudStyle;
  hudStyleAvailability: HudStyleAvailability;

  setHudDisabled: (disabled: boolean) => void;
  setCinematicBarsHeight: (height: number) => void;
  setPlayerStatusIndicator: (indicator: PlayerStatusIndicator) => void;
  setPlayerHudPosition: (position: PlayerHudPosition) => void;
  setVehicleHudStyle: (style: VehicleHudStyle) => void;

  updateSettings: (settings: {
    hudDisabled?: boolean;
    cinematicBarsHeight?: number;
    playerStatusIndicator?: PlayerStatusIndicator;
    playerHudPosition?: PlayerHudPosition;
    vehicleHudStyle?: VehicleHudStyle;
    hudStyleAvailability?: HudStyleAvailability;
  }) => void;
}

export const settingsStore = create<SettingsStore>((set) => ({
  hudDisabled: false,
  cinematicBarsHeight: 0,
  playerStatusIndicator: "ring",
  playerHudPosition: "bottom-left",
  vehicleHudStyle: "circular",
  hudStyleAvailability: {
    player: { square: true, bar: true, circle: true, ring: true },
    vehicle: { bars: true, "speedometer-column": true, circular: true, linear: true },
  },

  setHudDisabled: (disabled) => set({ hudDisabled: disabled }),
  setCinematicBarsHeight: (height) => set({ cinematicBarsHeight: height }),
  setPlayerStatusIndicator: (indicator) =>
    set({ playerStatusIndicator: indicator }),
  setPlayerHudPosition: (position) => set({ playerHudPosition: position }),
  setVehicleHudStyle: (style) => set({ vehicleHudStyle: style }),

  updateSettings: (settings) => set((state) => ({ ...state, ...settings })),
}));
