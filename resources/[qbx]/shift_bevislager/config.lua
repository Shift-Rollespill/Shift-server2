Config = {}

Config.Interact = "ox_target" -- ox_target or sleepless

Config.EvidenceLockers = {
  ["Hovedstasjon"] = {
    coords = vector3(478.10, -988.35, 30.69), -- Trello: flytt bevislager hit
    groups = { "police"},
    clearRank = 2,
    deleteRank = 4,
    stashWeight = 500000,
    stashSlots = 20,
    heading = 274.131,
    length = 2.0,
    width = 1.0,
  minZ = 29.2,
  maxZ = 32.2
  },
  ["Kripos"] = {
    coords = vector3(848.26, -1313.62, 28.24),
    groups = { "police" },
    clearRank = 2,
    deleteRank = 4,
    stashWeight = 500000,
    stashSlots = 20,
    heading = 183.65,
    length = 5.0,
    width = 0.5,
  minZ = 25.24,
  maxZ = 29.24
  }
}