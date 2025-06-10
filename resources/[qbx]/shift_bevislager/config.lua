Config = {}

Config.Interact = "ox_target" -- ox_target or sleepless

Config.EvidenceLockers = {
  ["Hovedstasjon"] = {
    coords = vector3(461.58, -1005.3, 26.21),
    groups = { "police"},
    clearRank = 2,
    deleteRank = 4,
    stashWeight = 500000,
    stashSlots = 20,
    heading = 88.66,
    length = 4.4,
    width = 0.5,
    minZ = 23.61,
    maxZ = 27.61
  },
  ["Kripos"] = {
    coords = vector3(848.26, -1313.62, 28.24),
    groups = { "kripos" },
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