---@type number
Shared.MaxFrequency = 1000.00 -- Max Limit of Radio Channel

-- One radio can be tuned to this many channels at once: one transmit (TX) channel
-- that push-to-talk goes out on, the rest receive-only (RX).
Shared.MaxChannels = 5

-- Rows per channel in the on-screen list before the rest collapse into "+N til".
Shared.OverlayMaxRows = 5

-- GTA blip colour ids (shift_dutygps Config.CallsignColors) as screen colours, so a
-- person's dot in the radio list matches their blip on the map.
Shared.BlipColours = {
    [0] = '#FEFEFE', [1] = '#E03232', [2] = '#71CB71', [3] = '#5DB6E5', [4] = '#F0F0F0',
    [5] = '#EEC64E', [6] = '#C25050', [7] = '#9C6EAF', [8] = '#FE7AC3', [9] = '#F59D79',
    [10] = '#B18F83', [11] = '#8DCEA7', [12] = '#70A8AE', [13] = '#D3D1E7', [14] = '#8F7E98',
    [15] = '#6AC4BF', [16] = '#D5C398', [17] = '#EA8E50', [18] = '#97CAE9', [19] = '#B26287',
    [20] = '#8F8D79', [21] = '#A6755E', [22] = '#AFA8A8', [23] = '#E78D9A', [24] = '#BBD65B',
    [25] = '#0C7B56', [26] = '#7AC3FE', [27] = '#AB3CE6', [28] = '#CDA80C', [29] = '#4561AB',
    [30] = '#29A5B8',
}
-- Players without a callsign (civilians, or no MDT entry).
Shared.NoCallsignColour = '#8A939C'

---@class Jammer
---@field state boolean
---@field model string
---@field permission string[]
---@field default table
---@field range table

---@type Jammer
Shared.Jammer = {
    state = false, -- to use jammer system or not 
    model = 'sm_prop_smug_jammer', -- prop to spawn for jammer
    permission = {"police"}, -- permission how can setup jammer (job/gang)
    default = {}, -- default jammer setup location 
    range = {
        min = 10.0,
        max = 100.0,
        step = 5.0,
        default = 30.0
    }
}

---@type string[]
Shared.RadioItem = {
    'radio'
}

---@class Battery
---@field state boolean
---@field consume number
---@field depletionTime number

---@type Battery
Shared.Battery = {
    state = false, -- to use battery system or not
    consume = 1, -- battery consume rate
    depletionTime = 1, -- in minute, every 1 minute battery will decrease by consume value
}

---@type [string]: string
-- Names shown on the radio and in the channel lists. Keys are whole channel numbers.
Shared.RadioNames = {
    ["1"] = "OP-SENTRAL",
    ["2"] = "OP-HOVED",
    ["3"] = "OP-2",
    ["4"] = "OP-3",
    ["5"] = "OP-BAPS",
    ["6"] = "OH-SENTRAL",
    ["7"] = "OH-HOVED",
    ["8"] = "OH-2",
    ["9"] = "OH-3",
}

-- Who may tune a channel (transmit or listen). Decimals follow their whole number:
-- 2.50 has the same rules as 2. Job channels also require being on duty.
local police, health, both = {"police"}, {"ambulance"}, {"police", "ambulance"}
Shared.RestrictedChannels = {
    [1] = { type = 'job', name = police },  -- OP-SENTRAL
    [2] = { type = 'job', name = police },  -- OP-HOVED
    [3] = { type = 'job', name = police },  -- OP-2
    [4] = { type = 'job', name = police },  -- OP-3
    [5] = { type = 'job', name = both },    -- OP-BAPS: begge nødetatene
    [6] = { type = 'job', name = health },  -- OH-SENTRAL
    [7] = { type = 'job', name = health },  -- OH-HOVED
    [8] = { type = 'job', name = health },  -- OH-2
    [9] = { type = 'job', name = health },  -- OH-3
}

lib.locale()