local bags = {[40] = true, [41] = true, [44] = true, [45] = true}

return {
    enableExtraMenu = true,
    flipTime = 15000,

    menuItems = {
        {
            id = 'citizen',
            icon = 'user',
            label = 'Borger',
            items = {
                {
                    id = 'getintrunk',
                    icon = 'car',
                    label = 'Gå inn i bagasjerom',
                    event = 'qb-trunk:client:GetIn'
                },
                {
                    id = 'emotes',
                    label = 'Animasjoner',
                    icon = 'face-grin-squint-tears',
                    onSelect = function()
                        ExecuteCommand('em')
                    end
                },
            },
        },
        {
            id = 'escort',
            icon = 'user-group',
            label = 'Eskorter',
            onSelect = function()
                exports.shift_police:escortClosest()
            end
        },
        {
            id = 'quickEmotes',
            icon = 'bolt',
            label = 'Raske emotes',
            items = {
                { id = 'qeWave', icon = 'hand', label = 'Vinke', command = 'e', args = 'wave' },
                { id = 'qeThumbsup', icon = 'thumbs-up', label = 'Tommel opp', command = 'e', args = 'thumbsup' },
                { id = 'qePoint', icon = 'hand-point-right', label = 'Peke', command = 'e', args = 'point' },
                { id = 'qeCrossarms', icon = 'user', label = 'Kryss armene', command = 'e', args = 'crossarms' },
                { id = 'qeFacepalm', icon = 'face-flushed', label = 'Facepalm', command = 'e', args = 'facepalm' },
                { id = 'qeShrug', icon = 'question', label = 'Trekke på skuldrene', command = 'e', args = 'shrug' },
                { id = 'qeSalute', icon = 'person-military-pointing', label = 'Honnør', command = 'e', args = 'salute' },
                { id = 'qeCancel', icon = 'xmark', label = 'Stopp', command = 'e', args = 'c' },
            },
        },
        {
            id = 'clothing',
            icon = 'shirt',
            label = 'Klær',
            items = {
                {
                    id = 'hat',
                    icon = 'hat-cowboy-side',
                    label = 'Hatt',
                    event = 'qb-radialmenu:ToggleProps',
                    args = 'Hat',
                    keepOpen = true,
                },
                {
                    id = 'glasses',
                    icon = 'glasses',
                    label = 'Briller',
                    event = 'qb-radialmenu:ToggleProps',
                    args = 'Glasses',
                    keepOpen = true,
                },
                {
                    id = 'mask',
                    icon = 'masks-theater',
                    label = 'Maske',
                    event = 'qb-radialmenu:ToggleClothing',
                    args = {id = 'Mask'},
                    keepOpen = true,
                },
                {
                    id = 'top',
                    icon = 'shirt',
                    label = 'Overdel',
                    event = 'qb-radialmenu:ToggleClothing',
                    args = {id = 'Top'},
                    keepOpen = true,
                },
                {
                    id = 'pants',
                    icon = 'person',
                    label = 'Bukse',
                    event = 'qb-radialmenu:ToggleClothing',
                    args = {id = 'Pants'},
                    keepOpen = true,
                },
                {
                    id = 'shoes',
                    icon = 'shoe-prints',
                    label = 'Sko',
                    event = 'qb-radialmenu:ToggleClothing',
                    args = {id = 'Shoes'},
                    keepOpen = true,
                },
                {
                    id = 'clothingMore',
                    icon = 'plus',
                    label = 'Mer',
                    items = {
                        {
                            id = 'hair',
                            icon = 'scissors',
                            label = 'Hår opp/ned',
                            event = 'qb-radialmenu:ToggleClothing',
                            args = {id = 'Hair'},
                            keepOpen = true,
                        },
                        {
                            id = 'shirt',
                            icon = 'shirt',
                            label = 'Skjorte',
                            event = 'qb-radialmenu:ToggleClothing',
                            args = {id = 'Shirt'},
                            keepOpen = true,
                        },
                        {
                            id = 'vest',
                            icon = 'vest',
                            label = 'Vest',
                            event = 'qb-radialmenu:ToggleClothing',
                            args = {id = 'Vest'},
                            keepOpen = true,
                        },
                        {
                            id = 'gloves',
                            icon = 'mitten',
                            label = 'Hansker',
                            event = 'qb-radialmenu:ToggleClothing',
                            args = {id = 'Gloves'},
                            keepOpen = true,
                        },
                        {
                            id = 'visor',
                            icon = 'hat-cowboy',
                            label = 'Skjerm/visir',
                            event = 'qb-radialmenu:ToggleProps',
                            args = 'Visor',
                            keepOpen = true,
                        },
                        {
                            id = 'bag',
                            icon = 'suitcase',
                            label = 'Åpne/lukk veske',
                            event = 'qb-radialmenu:ToggleClothing',
                            args = {id = 'Bag'},
                            keepOpen = true,
                        },
                        {
                            id = 'bagoff',
                            icon = 'suitcase',
                            label = 'Ta av/på veske',
                            event = 'qb-radialmenu:ToggleClothing',
                            args = {id = 'Bagoff'},
                            keepOpen = true,
                        },
                        {
                            id = 'jewelry',
                            icon = 'ring',
                            label = 'Smykker',
                            items = {
                                {
                                    id = 'ear',
                                    icon = 'ear-deaf',
                                    label = 'Øre',
                                    event = 'qb-radialmenu:ToggleProps',
                                    args = 'Ear',
                                    keepOpen = true,
                                },
                                {
                                    id = 'neck',
                                    icon = 'user-tie',
                                    label = 'Hals',
                                    event = 'qb-radialmenu:ToggleClothing',
                                    args = {id = 'Neck'},
                                    keepOpen = true,
                                },
                                {
                                    id = 'watch',
                                    icon = 'stopwatch',
                                    label = 'Klokke',
                                    event = 'qb-radialmenu:ToggleProps',
                                    args = 'Watch',
                                    keepOpen = true,
                                },
                                {
                                    id = 'bracelet',
                                    icon = 'ring',
                                    label = 'Armbånd',
                                    event = 'qb-radialmenu:ToggleProps',
                                    args = 'Bracelet',
                                    keepOpen = true,
                                },
                            },
                        },
                    },
                },
                {
                    id = 'resetClothing',
                    icon = 'rotate-left',
                    label = 'Ta på alt igjen',
                    onSelect = function()
                        if not ResetClothing(true) then
                            Notify('Du har ikke tatt av deg noe.', 'error')
                        end
                    end,
                },
            },
        },
    },

    -- Egne knapper rett på hovedmenyen (ikke under «Jobb») mens man er på vakt.
    jobTopItems = {
        police = {
            {
                id = 'policeSearch',
                icon = 'magnifying-glass',
                label = 'Søk',
                onSelect = function()
                    exports.shift_police:searchClosest()
                end
            },
        },
    },

    -- Helse (ambulance) har egen «EMS»-meny fra wasabi_ambulance (game/client/radial.lua).
    jobItems = {
        police = {
            {
                id = 'emergencyButton',
                icon = 'bell',
                label = 'Panikk knapp',
                onSelect = function()
                    ExecuteCommand('meg *Trykker på Panikk-knapp*')
                    exports['ps-dispatch']:OfficerInDistress()
                end
            },
            {
                id = 'trafficStop',
                icon = 'traffic-light',
                label = 'Trafikkstopp',
                event = 'ps-mdt:client:trafficStop',
            },
        },
    },

    gangItems = {},

    -- Kjøretøymenyen vises bare når du sitter i et kjøretøy (se setupVehicleMenu i client/main.lua).
    vehicleDoors = {
        id = 'vehicleDoors',
        icon = 'car-side',
        label = 'Dører',
        items = {
            {
                id = 'door0',
                icon = 'car-side',
                label = 'Fører',
                event = 'qb-radialmenu:client:openDoor',
                args = 0,
                keepOpen = true,
            },
            {
                id = 'door1',
                icon = 'car-side',
                label = 'Passasjer',
                event = 'qb-radialmenu:client:openDoor',
                args = 1,
                keepOpen = true,
            },
            {
                id = 'door2',
                icon = 'car-side',
                label = 'Bak venstre',
                event = 'qb-radialmenu:client:openDoor',
                args = 2,
                keepOpen = true,
            },
            {
                id = 'door3',
                icon = 'car-side',
                label = 'Bak høyre',
                event = 'qb-radialmenu:client:openDoor',
                args = 3,
                keepOpen = true,
            },
            {
                id = 'door4',
                icon = 'car-rear',
                label = 'Panser',
                event = 'qb-radialmenu:client:openDoor',
                args = 4,
                keepOpen = true,
            },
            {
                id = 'door5',
                icon = 'box-open',
                label = 'Bagasjerom',
                event = 'qb-radialmenu:client:openDoor',
                args = 5,
                keepOpen = true,
            },
        },
    },

    vehicleWindows = {
        id = 'vehicleWindows',
        icon = 'window-maximize',
        label = 'Vinduer',
        items = {
            {
                id = 'window0',
                icon = 'window-maximize',
                label = 'Fører',
                event = 'qbx_radialmenu:client:toggleWindows',
                args = 0,
                keepOpen = true,
            },
            {
                id = 'window1',
                icon = 'window-maximize',
                label = 'Passasjer',
                event = 'qbx_radialmenu:client:toggleWindows',
                args = 1,
                keepOpen = true,
            },
            {
                id = 'window2',
                icon = 'window-maximize',
                label = 'Bak venstre',
                event = 'qbx_radialmenu:client:toggleWindows',
                args = 2,
                keepOpen = true,
            },
            {
                id = 'window3',
                icon = 'window-maximize',
                label = 'Bak høyre',
                event = 'qbx_radialmenu:client:toggleWindows',
                args = 3,
                keepOpen = true,
            },
        },
    },

    vehmusikk = {
        id = 'vehmusikk',
        icon = 'music',
        label = 'Carplay',
        event = 'shift_carplay:carplay',
    },

    vehicleExtras = {
        id = 'vehicleExtras',
        icon = 'plus',
        label = 'Kjøretøy Ekstra',
        items = {
            {
                id = 'extra1',
                icon = 'box-open',
                label = 'Extra 1',
                event = 'radialmenu:client:setExtra',
                args = 1,
            },
            {
                id = 'extra2',
                icon = 'box-open',
                label = 'Extra 2',
                event = 'radialmenu:client:setExtra',
                args = 2,
            },
            {
                id = 'extra3',
                icon = 'box-open',
                label = 'Extra 3',
                event = 'radialmenu:client:setExtra',
                args = 3,
            },
            {
                id = 'extra4',
                icon = 'box-open',
                label = 'Extra 4',
                event = 'radialmenu:client:setExtra',
                args = 4,
            },
            {
                id = 'extra5',
                icon = 'box-open',
                label = 'Extra 5',
                event = 'radialmenu:client:setExtra',
                args = 5,
            },
            {
                id = 'extra6',
                icon = 'box-open',
                label = 'Extra 6',
                event = 'radialmenu:client:setExtra',
                args = 6,
            },
            {
                id = 'extra7',
                icon = 'box-open',
                label = 'Extra 7',
                event = 'radialmenu:client:setExtra',
                args = 7,
            },
            {
                id = 'extra8',
                icon = 'box-open',
                label = 'Extra 8',
                event = 'radialmenu:client:setExtra',
                args = 8,
            },
            {
                id = 'extra9',
                icon = 'box-open',
                label = 'Extra 9',
                event = 'radialmenu:client:setExtra',
                args = 9,
            },
            {
                id = 'extra10',
                icon = 'box-open',
                label = 'Extra 10',
                event = 'radialmenu:client:setExtra',
                args = 10,
            },
            {
                id = 'extra11',
                icon = 'box-open',
                label = 'Extra 11',
                event = 'radialmenu:client:setExtra',
                args = 11,
            },
            {
                id = 'extra12',
                icon = 'box-open',
                label = 'Extra 12',
                event = 'radialmenu:client:setExtra',
                args = 12,
            },
            {
                id = 'extra13',
                icon = 'box-open',
                label = 'Extra 13',
                event = 'radialmenu:client:setExtra',
                args = 13,
            },
        },
    },

    trunkClasses = {
        [0] = {allowed = true, x = 0.0, y = -1.5, z = 0.0}, -- Coupes
        [1] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Sedans
        [2] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- SUVs
        [3] = {allowed = true, x = 0.0, y = -1.5, z = 0.0}, -- Coupes
        [4] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Muscle
        [5] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Sports Classics
        [6] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Sports
        [7] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Super
        [8] = {allowed = false, x = 0.0, y = -1.0, z = 0.25}, -- Motorcycles
        [9] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Off-road
        [10] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Industrial
        [11] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Utility
        [12] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Vans
        [13] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Cycles
        [14] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Boats
        [15] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Helicopters
        [16] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Planes
        [17] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Service
        [18] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Emergency
        [19] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Military
        [20] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Commercial
        [21] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Trains
    },

    clothingCommands = {
        top = {
            Func = function() ToggleClothing({'Top'}) end,
            Sprite = 'top',
            Desc = 'Take your shirt off/on',
            Button = 1,
            Name = 'Torso',
        },
        gloves = {
            Func = function() ToggleClothing({'Gloves'}) end,
            Sprite = 'gloves',
            Desc = 'Take your gloves off/on',
            Button = 2,
            Name = 'Gloves',
        },
        visor = {
            Func = function() ToggleProps({'Visor'}) end,
            Sprite = 'visor',
            Desc = 'Toggle hat variation',
            Button = 3,
            Name = 'Visor',
        },
        bag = {
            Func = function() ToggleClothing({'Bag'}) end,
            Sprite = 'bag',
            Desc = 'Opens or closes your bag',
            Button = 8,
            Name = 'Bag',
        },
        shoes = {
            Func = function() ToggleClothing({'Shoes'}) end,
            Sprite = 'shoes',
            Desc = 'Take your shoes off/on',
            Button = 5,
            Name = 'Shoes',
        },
        vest = {
            Func = function() ToggleClothing({'Vest'}) end,
            Sprite = 'vest',
            Desc = 'Take your vest off/on',
            Button = 14,
            Name = 'Vest',
        },
        hair = {
            Func = function() ToggleClothing({'Hair'}) end,
            Sprite = 'hair',
            Desc = 'Put your hair up/down',
            Button = 7,
            Name = 'Hair',
        },
        hat = {
            Func = function() ToggleProps({'Hat'}) end,
            Sprite = 'hat',
            Desc = 'Take your hat off/on',
            Button = 4,
            Name = 'Hat',
        },
        glasses = {
            Func = function() ToggleProps({'Glasses'}) end,
            Sprite = 'glasses',
            Desc = 'Take your glasses off/on',
            Button = 9,
            Name = 'Glasses',
        },
        ear = {
            Func = function() ToggleProps({'Ear'}) end,
            Sprite = 'ear',
            Desc = 'Take your ear accessory off/on',
            Button = 10,
            Name = 'Ear',
        },
        neck = {
            Func = function() ToggleClothing({'Neck'}) end,
            Sprite = 'neck',
            Desc = 'Take your neck accessory off/on',
            Button = 11,
            Name = 'Neck',
        },
        watch = {
            Func = function() ToggleProps({'Watch'}) end,
            Sprite = 'watch',
            Desc = 'Take your watch off/on',
            Button = 12,
            Name = 'Watch',
            Rotation = 5.0,
        },
        bracelet = {
            Func = function() ToggleProps({'Bracelet'}) end,
            Sprite = 'bracelet',
            Desc = 'Take your bracelet off/on',
            Button = 13,
            Name = 'Bracelet',
        },
        mask = {
            Func = function() ToggleClothing({'Mask'}) end,
            Sprite = 'mask',
            Desc = 'Take your mask off/on',
            Button = 6,
            Name = 'Mask',
        },

        pants = {
            Func = function() ToggleClothing({'Pants', true}) end,
            Sprite = 'pants',
            Desc = 'Take your pants off/on',
            Name = 'Pants',
            OffsetX = -0.04,
            OffsetY = 0.0,
        },
        shirt = {
            Func = function() ToggleClothing({'Shirt', true}) end,
            Sprite = 'shirt',
            Desc = 'Take your shirt off/on',
            Name = 'shirt',
            OffsetX = 0.04,
            OffsetY = 0.0,
        },
        reset = {
            Func = function()
                if not ResetClothing(true) then
                    Notify('Nothing To Reset', 'error')
                end
            end,
            Sprite = 'reset',
            Desc = 'Revert everything back to normal',
            Name = 'reset',
            OffsetX = 0.12,
            OffsetY = 0.2,
            Rotate = true
        },
        bagoff = {
            Func = function() ToggleClothing({'Bagoff', true}) end,
            Sprite = 'bagoff',
            SpriteFunc = function()
                local Bag = GetPedDrawableVariation(cache.ped, 5)
                local BagOff = LastEquipped['Bagoff']
                if LastEquipped['Bagoff'] then
                    if bags[BagOff.Drawable] then
                        return 'bagoff'
                    else
                        return 'paraoff'
                    end
                end
                if Bag ~= 0 then
                    if bags[Bag] then
                        return 'bagoff'
                    else
                        return 'paraoff'
                    end
                else
                    return false
                end
            end,
            Desc = 'Take your bag off/on',
            Name = 'bagoff',
            OffsetX = -0.12,
            OffsetY = 0.2,
        }
    },
}