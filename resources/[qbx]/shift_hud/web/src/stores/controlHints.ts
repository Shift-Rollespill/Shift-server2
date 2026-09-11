import { create } from "zustand";
import { ControlHintsStore } from "../typings/controlHints";
import { isEnvBrowser } from "../utils/misc";

export const controlHintsStore = create<ControlHintsStore>(() => ({
  open: isEnvBrowser(),
  segments: isEnvBrowser()
    ? [
        { key: "E", label: "Samhandle" },
        { key: "G", label: "Avbryt" },
      ]
    : [],
}));
