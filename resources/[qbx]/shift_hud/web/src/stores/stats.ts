import { create } from "zustand";
import { StatsStore } from "../typings/stats";
import { CompassStore } from "../typings/stats";
import { VehicleStore } from "../typings/stats";
import { MinimapStore } from "../typings/stats";
import { isEnvBrowser } from "../utils/misc";

export const statsStore = create<StatsStore>((set) => ({
  open: isEnvBrowser() ? true : false,
  health: isEnvBrowser() ? 100 : 0,
  armor: isEnvBrowser() ? 10 : 0,
  hunger: isEnvBrowser() ? 55 : 0,
  thirst: isEnvBrowser() ? 66 : 0,
  stress: isEnvBrowser() ? 30 : 0,
  stamina: isEnvBrowser() ? 100 : 0,
  voice: isEnvBrowser() ? 3.0 : 0,
  talking: false,
}));

export const compassStore = create<CompassStore>((set) => ({
  open: isEnvBrowser() ? true : false,
  currentStreet: "Eksempelveien",
  nextStreet: "Sidegate",
  zone: "Sentrum",
  direction: "NW",
  heading: 223,
  routeActive: isEnvBrowser() ? true : false,
  routeDistance: 0.71,
  routeUnit: "mi",
  routeDirection: "up",
}));

export const vehicleStore = create<VehicleStore>((set) => ({
  open: isEnvBrowser() ? true : false,
  isHelicopter: false,
  speed: isEnvBrowser() ? 101 : 0,
  altitude: isEnvBrowser() ? 197 : 0,
  pitch: isEnvBrowser() ? 8 : 0,
  roll: isEnvBrowser() ? 12 : 0,
  speedUnit: "KMT",
  rpm: isEnvBrowser() ? 20 : 0,
  gears: isEnvBrowser() ? 8 : 0,
  currentGear: 'R',
  fuel: isEnvBrowser() ? 50 : 0,
  nos: isEnvBrowser() ? 50 : 0,
  engineHealth: isEnvBrowser() ? 66 : 0,
  seatbelt: isEnvBrowser() ? true : false,
  harness: isEnvBrowser() ? true : false,
  distance: isEnvBrowser() ? 22 : 0,
  locked: isEnvBrowser() ? true : false,
  isElectric: false,
}));

// Screen-space geometry shared with the native radar animation.
export const minimapStore = create<MinimapStore>((set) => ({
  scale: isEnvBrowser() ? 1 : 0,
  visibility: isEnvBrowser(),
  loaded: false,
  top: isEnvBrowser() ? 0.0625 : 0,
  left: isEnvBrowser() ? 0.86875 : 0,
  width: isEnvBrowser() ? 0.1125 : 0,
  // Preview dimensions match the 16:9 reference.
  height: isEnvBrowser() ? 0.2 : 0,
  setMinimapData: (data) => set({ ...data, loaded: true }),
}));
