return {
units       = 'kmh',          -- km/t
breaktire   = true,

threshold = {
    health = 30.0,            -- forskjell i kjøretøy-helse før hjul kan ryke
    speed  = 55.0,            -- Δhastighet (km/t) før hjul kan ryke
    heavy  = 120.0,           -- Δhastighet (km/t) for total disable
},

-- lavere = mindre skade
globalmultiplier = 8.0,

classmultiplier = {
    [0]  = 1.05,  -- Compacts (lette, mindre crumple)
           1.00,  -- Sedans
           0.95,  -- SUVs (tyngre, tåler mer)
           1.00,  -- Coupes
           1.10,  -- Muscle (eldre konstruksjon)
           1.05,  -- Sports Classics
           0.95,  -- Sports (nyere sikkerhet)
           0.90,  -- Super (monocoque, god sikkerhet)
           1.60,  -- Motorcycles (svært sårbare)
           0.90,  -- Off-road (robuste rammer)
           0.70,  -- Industrial
           0.80,  -- Utility
           0.95,  -- Vans
           2.00,  -- Bicycles
           0.80,  -- Boats
           0.90,  -- Helicopters
           0.90,  -- Planes
           0.85,  -- Service
           0.90,  -- Emergency (forsterket)
           0.60,  -- Military
           0.80,  -- Commercial (lastebiler/busser)
           0.30,  -- Trains
           1.20,  -- Open Wheel (følsomme, høy skade)
},
    regulated = {               -- Prevent controls for vehicle class while flipped/airborne
        [0] =   true,           -- 0: Compacts
                true,           -- 1: Sedans
                true,           -- 2: SUVs
                true,           -- 3: Coupes
                true,           -- 4: Muscle
                true,           -- 5: Sports Classics
                true,           -- 6: Sports
                true,           -- 7: Super
                false,          -- 8: Motorcycles
                true,           -- 9: Off-road
                true,           -- 10: Industrial
                true,           -- 11: Utility
                true,           -- 12: Vans
                false,          -- 13: Bicycles
                false,          -- 14: Boats
                false,          -- 15: Helicopters
                false,          -- 16: Planes
                true,           -- 17: Service
                true,           -- 18: Emergency
                false,          -- 19: Military
                true,           -- 20: Commercial
                false,          -- 21: Trains
                true,           -- 22: Open Wheel
    },
    backengine = {
        [`ninef`] = true,
        [`adder`] = true,
        [`vagner`] = true,
        [`t20`] = true,
        [`infernus`] = true,
        [`zentorno`] = true,
        [`reaper`] = true,
        [`comet2`] = true,
        [`jester`] = true,
        [`jester2`] = true,
        [`cheetah`] = true,
        [`cheetah2`] = true,
        [`prototipo`] = true,
        [`turismor`] = true,
        [`pfister811`] = true,
        [`ardent`] = true,
        [`nero`] = true,
        [`nero2`] = true,
        [`tempesta`] = true,
        [`vacca`] = true,
        [`bullet`] = true,
        [`osiris`] = true,
        [`entityxf`] = true,
        [`turismo2`] = true,
        [`fmj`] = true,
        [`re7b`] = true,
        [`tyrus`] = true,
        [`italigtb`] = true,
        [`penetrator`] = true,
        [`monroe`] = true,
        [`ninef2`] = true,
        [`stingergt`] = true,
        [`surfer`] = true,
        [`surfer2`] = true,
        [`comet3`] = true,
    }
}