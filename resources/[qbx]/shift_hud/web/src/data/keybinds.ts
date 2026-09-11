// Real keybinds registered across this server's resources (via RegisterKeyMapping
// or ox_lib's lib.addKeybind), gathered by reading the actual resource configs —
// not placeholders. There is no existing category taxonomy anywhere in the
// codebase, so these categories were invented for this screen. Blank-key/inactive
// bugs found in that pass are called out per-entry via the `note` field rather
// than silently hidden or fixed here.
//
// Key display is intentionally a hardcoded fallback for this data-driven list —
// unlike the Control-Hint-Bar, this is a reference screen, not a live prompt, so
// it doesn't resolve keys via GetControlInstructionalButton. If a player rebinds
// a key, this list will show the *default* key.

export type KeybindCategory =
  | "Generelt"
  | "Bevegelse"
  | "Kamp"
  | "Kjøretøy"
  | "Inventar"
  | "Radio"
  | "Emotes"
  | "Jobb"
  | "Eiendom"
  | "Admin"
  | "Minispill";

export type Keybind = {
  resource: string;
  command: string;
  label: string;
  key: string;
  secondaryKey?: string;
  category: KeybindCategory;
  note?: string;
};

export const keybinds: Keybind[] = [
  // Generelt
  { resource: "ox_lib", command: "cancelprogress", label: "Avbryt progresjonsbar", key: "X", category: "Generelt" },
  { resource: "ox_target", command: "ox_target", label: "Sikt / Target", key: "ALT", category: "Generelt" },
  { resource: "ox_lib", command: "ox_lib-radial", label: "Åpne radialmeny", key: "Z", category: "Generelt" },
  { resource: "shift_hud", command: "settings", label: "Åpne innstillinger", key: "I", category: "Generelt" },
  { resource: "shift_drugs", command: "shift_drugs_smoke_drag", label: "Ta et trekk av røyken", key: "E", category: "Generelt" },
  { resource: "shift_drugs", command: "shift_drugs_smoke_toggle", label: "Bytt mellom hånd og munn", key: "H", category: "Generelt" },
  { resource: "shift_drugs", command: "shift_drugs_smoke_throw", label: "Kast røyken", key: "G", category: "Generelt" },

  // Bevegelse
  { resource: "shift_sit", command: "siton", label: "Sett deg (sete)", key: "E", category: "Bevegelse" },
  { resource: "shift_sit", command: "layon", label: "Legg deg (seng/benk)", key: "G", category: "Bevegelse" },
  { resource: "shift_sit", command: "getup", label: "Reis deg", key: "X", category: "Bevegelse" },
  { resource: "shift_smallresources", command: "passage", label: "Gå gjennom passasje", key: "E", secondaryKey: "PAD DIGITAL", category: "Bevegelse" },

  // Kamp
  { resource: "ox_inventory", command: "reloadweapon", label: "Lad våpenet", key: "R", category: "Kamp" },
  { resource: "shift_police", command: "handsup", label: "Hendene opp", key: "X", category: "Kamp" },
  { resource: "shift_smallresources", command: "takle", label: "Takle spillere", key: "ALT", category: "Kamp" },

  // Kjøretøy
  { resource: "shift_vehiclekeys", command: "searchkeys", label: "Let etter kjøretøynøkler", key: "H", secondaryKey: "PAD R-INDEX", category: "Kjøretøy" },
  { resource: "shift_vehiclekeys", command: "togglelocks", label: "Lås / lås opp kjøretøy", key: "L", category: "Kjøretøy" },
  { resource: "shift_vehiclekeys", command: "toggleengine", label: "Slå motor av/på", key: "—", category: "Kjøretøy", note: "Ubundet i dag — config.keySearchBind mangler i ressursens config, meldt som feil" },
  { resource: "shift_smallresources", command: "pushvehicle", label: "Skyv ødelagt kjøretøy", key: "E", category: "Kjøretøy" },
  { resource: "shift_smallresources", command: "pushvehicle_left", label: "Sving til venstre (dytting)", key: "A", category: "Kjøretøy" },
  { resource: "shift_smallresources", command: "pushvehicle_right", label: "Sving til høyre (dytting)", key: "D", category: "Kjøretøy" },
  { resource: "shift_smallresources", command: "shuffleSeat", label: "Bytt sete", key: "Y", category: "Kjøretøy" },
  { resource: "shift_smallresources", command: "toggle_cruise_control", label: "Slå av/på fartsholder", key: "Y", category: "Kjøretøy" },

  // Inventar
  { resource: "ox_inventory", command: "inv", label: "Åpne inventar", key: "TAB", category: "Inventar" },
  { resource: "ox_inventory", command: "inv2", label: "Åpne sekundært inventar", key: "K", category: "Inventar" },
  { resource: "ox_inventory", command: "hotbar", label: "Vis hotbar", key: "F1", category: "Inventar" },
  { resource: "ox_inventory", command: "hotkey1", label: "Bruk hotbar-objekt 1", key: "1", category: "Inventar" },
  { resource: "ox_inventory", command: "hotkey2", label: "Bruk hotbar-objekt 2", key: "2", category: "Inventar" },
  { resource: "ox_inventory", command: "hotkey3", label: "Bruk hotbar-objekt 3", key: "3", category: "Inventar" },
  { resource: "ox_inventory", command: "hotkey4", label: "Bruk hotbar-objekt 4", key: "4", category: "Inventar" },
  { resource: "ox_inventory", command: "hotkey5", label: "Bruk hotbar-objekt 5", key: "5", category: "Inventar" },

  // Radio
  { resource: "pma-voice", command: "+radiotalk", label: "Snakk over radio", key: "ALT", category: "Radio" },
  { resource: "pma-voice", command: "cycleproximity", label: "Bytt nærhetsavstand (tale)", key: "§", category: "Radio" },
  { resource: "mm_radio", command: "radio", label: "Åpne radio", key: "=", category: "Radio" },
  { resource: "mm_radio", command: "+channel", label: "Neste radiokanal", key: ".", category: "Radio" },
  { resource: "mm_radio", command: "-channel", label: "Forrige radiokanal", key: ",", category: "Radio" },

  // Emotes
  { resource: "scully_emotemenu", command: "em", label: "Åpne emote-meny", key: "F5", category: "Emotes" },
  { resource: "scully_emotemenu", command: "stanceKey", label: "Holdning", key: "CTRL", category: "Emotes" },
  { resource: "scully_emotemenu", command: "ragdollKey", label: "Ragdoll", key: "U", category: "Emotes" },
  { resource: "scully_emotemenu", command: "pointKey", label: "Peke", key: "B", category: "Emotes" },
  { resource: "scully_emotemenu", command: "handsupKey", label: "Hender opp (emote)", key: "X", category: "Emotes" },
  { resource: "scully_emotemenu", command: "emoteCancelKey", label: "Avbryt emote", key: "X", category: "Emotes" },
  { resource: "scully_emotemenu", command: "ptfxKey", label: "Spill emote-effekt", key: "G", category: "Emotes" },

  // Jobb
  { resource: "wasabi_ambulance", command: "emsJobMenu", label: "Ambulanse-jobbmeny", key: "F6", category: "Jobb" },
  { resource: "ps-dispatch", command: "RespondToDispatch", label: "Sett wp til siste utrykning (hold)", key: "E", category: "Jobb" },
  { resource: "ps-dispatch", command: "OpenDispatchMenu", label: "Åpne dispatch-meny", key: "J", category: "Jobb" },
  { resource: "rcore_golf", command: "openlobbymenu", label: "Åpne golf-lobby", key: "E", category: "Jobb" },

  // Eiendom
  { resource: "nolag_properties", command: "property_menu:open", label: "Åpne eiendomsmeny", key: "F5", category: "Eiendom" },
  { resource: "shift_properties", command: "+gizmoTranslation", label: "Møbel-gizmo: flytt", key: "T", category: "Eiendom" },
  { resource: "shift_properties", command: "+gizmoRotation", label: "Møbel-gizmo: rotér", key: "R", category: "Eiendom" },
  { resource: "shift_properties", command: "+gizmoLocal", label: "Møbel-gizmo: lokal/global", key: "L", category: "Eiendom" },

  // Admin
  { resource: "dolu_tool", command: "dolu_tool:open", label: "Åpne Dolu Tool", key: "F3", category: "Admin" },
  { resource: "dolu_tool", command: "tpm", label: "Teleporter til markør", key: "F10", category: "Admin" },
  { resource: "dolu_tool", command: "noclip", label: "Slå av/på noclip", key: "F11", category: "Admin" },
  { resource: "shift_scenes", command: "createscene", label: "Lag scene", key: "I", category: "Admin" },
  { resource: "shift_scenes", command: "deletescene", label: "Slett scene", key: "DELETE", category: "Admin" },

  // Minispill
  { resource: "rcore_golf", command: "purchasemembership", label: "Kjøp golf-medlemskap", key: "E", category: "Minispill" },
];

export const keybindCategories: KeybindCategory[] = [
  "Generelt",
  "Bevegelse",
  "Kamp",
  "Kjøretøy",
  "Inventar",
  "Radio",
  "Emotes",
  "Jobb",
  "Eiendom",
  "Admin",
  "Minispill",
];
