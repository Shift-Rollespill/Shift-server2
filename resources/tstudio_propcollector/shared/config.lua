-- ============================================
-- TStudio Prop Collector — Configuration
-- Shared by client and server
-- ============================================

Config = {}

-- ============================================
-- Resource Identity
-- ============================================

Config.RESOURCE_NAME = GetCurrentResourceName()
Config.VERSION = '2.0.0'
Config.KVP_KEY = 'tstudio_propcollector_data'

-- ============================================
-- Modes
-- ============================================

Config.MODES = {
  DOORS = 'doors',
  CHAIRS = 'chairs',
}

Config.DEFAULT_MODE = Config.MODES.DOORS

-- ============================================
-- Scanning
-- ============================================

Config.SCAN_DEFAULTS = {
  radius = 10.0,
  minRadius = 1,
  maxRadius = 50,
  smartFilter = true,
  tickInterval = 500,
  idleInterval = 1000,
  -- When true, scanning works both inside interiors AND out in the world
  -- (useful for street furniture, outdoor chairs/benches, garage doors, etc.).
  -- When false, scanning requires the player to be inside an interior and
  -- auto-stops on exit (legacy behaviour).
  allowExterior = true,
}

Config.DUPLICATE_TOLERANCE = 0.5

-- ============================================
-- Door Patterns (smart filter)
-- ============================================

Config.DOOR_PATTERNS = {
  'door', '_gate', 'gate_', 'garage', 'fencegate',
  'hangar', 'celldoor', 'dvault', 'trapdoor',
}

Config.DOUBLE_DOOR = {
  maxZDiff = 0.3,
  maxHorizontalDist = 5.0,
}

-- ============================================
-- Chair / Seat Patterns (smart filter)
-- ============================================

Config.CHAIR_PATTERNS = {
  'chair', 'seat', 'bench', 'stool', 'couch', 'sofa',
  'barstool', 'lounger', 'pew', 'throne', 'armchair',
  'sit', 'cushion', 'recliner', 'settee', 'divan',
  'beanbag', 'hammock', 'swing_seat',
  'bed', 'mattress', 'stretcher', 'cot', 'bunk',
  'futon', 'sleeping_bag', 'sunbed',
}

Config.CHAIR_DEFAULTS = {
  pedOffset = { x = 0.0, y = 0.0, z = 0.0 },
  pedHeading = 0.0,
  animIndex = 2,
}

Config.MAX_SEATS_PER_CHAIR = 5

-- ============================================
-- Chair Sit Animations
-- Scenario-based: use TaskStartScenarioInPlace
-- Dict-based: use TaskPlayAnim with dict+anim
-- ============================================

Config.CHAIR_ANIMATIONS = {
  -- Scenario-based (most common)
  { label = 'Chair (MP)',        scenario = 'PROP_HUMAN_SEAT_CHAIR_MP_PLAYER' },
  { label = 'Chair',             scenario = 'PROP_HUMAN_SEAT_CHAIR' },
  { label = 'Chair Upright',     scenario = 'PROP_HUMAN_SEAT_CHAIR_UPRIGHT' },
  { label = 'Bench',             scenario = 'PROP_HUMAN_SEAT_BENCH' },
  { label = 'Armchair',          scenario = 'PROP_HUMAN_SEAT_ARMCHAIR' },
  { label = 'Bar Stool',         scenario = 'PROP_HUMAN_SEAT_BAR' },
  { label = 'Deck Chair',        scenario = 'PROP_HUMAN_SEAT_DECKCHAIR' },
  { label = 'Strip Watch',       scenario = 'PROP_HUMAN_SEAT_STRIP_WATCH' },
  { label = 'Sun Lounger',       scenario = 'PROP_HUMAN_SEAT_SUNLOUNGER' },
  { label = 'Bus Stop',          scenario = 'PROP_HUMAN_SEAT_BUS_STOP_WAIT' },
  { label = 'Ledge',             scenario = 'WORLD_HUMAN_SEAT_LEDGE' },
  { label = 'Picnic',            scenario = 'WORLD_HUMAN_PICNIC' },
  { label = 'Sunbathe',          scenario = 'WORLD_HUMAN_SUNBATHE' },
  { label = 'Sunbathe (Back)',    scenario = 'WORLD_HUMAN_SUNBATHE_BACK' },
  { label = 'Yoga',               scenario = 'WORLD_HUMAN_YOGA' },
  -- Dict-based
  { label = 'Sit (Phone)',       dict = 'anim@amb@business@bgen@bgen_no_work@', anim = 'sit_phone_phoneputdown_idle_nowork' },
  { label = 'Sunlounger (F)',    dict = 'amb@prop_human_seat_sunlounger@female@idle_a', anim = 'idle_a' },
  { label = 'Sunlounger (M)',    dict = 'amb@prop_human_seat_sunlounger@male@base', anim = 'base' },
}

-- ============================================
-- Gizmo Settings
-- ============================================

Config.GIZMO = {
  axisLength = 0.5,
  hitRadius = 0.05,
  moveSpeed = 0.01,
  headingStep = 5.0,

  colors = {
    x = { r = 255, g = 60, b = 60, a = 255 },
    y = { r = 60, g = 255, b = 60, a = 255 },
    z = { r = 60, g = 120, b = 255, a = 255 },
    hover = { r = 255, g = 255, b = 0, a = 255 },
  },

  pedModel = 'a_m_y_hipster_01',
}

-- ============================================
-- Visuals
-- ============================================

Config.VISUALS = {
  marker = {
    type = 28,
    offsetZ = 1.5,
    scale = { x = 0.3, y = 0.3, z = 0.3 },
    color = { r = 255, g = 140, b = 120, a = 200 },
    rotation = { x = 0.0, y = 180.0, z = 0.0 },
  },

  outline = {
    door = { r = 130, g = 200, b = 255, a = 180 },
    chair = { r = 255, g = 180, b = 100, a = 180 },
    gizmoTarget = { r = 255, g = 255, b = 100, a = 220 },
  },
}

-- ============================================
-- Export Settings
-- ============================================

Config.EXPORT = {
  coordPrecision = 4,
  headingPrecision = 2,
  maxLabelLength = 50,

  doorFormats = { 'json', 'jaksam', 'ox_doorlock', 'rcore' },
  chairFormats = { 'json' },
}

-- ============================================
-- UI / Keybind
-- ============================================

Config.UI = {
  command = 'propcollector',
  keybind = 'F7',
  keybindLabel = 'Open Prop Collector',
}
