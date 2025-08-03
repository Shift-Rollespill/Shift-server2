cfg.items = {
    c4 = 'bt_c4',
    hackdevice = 'bt_hackdevice',
    gastank = 'bt_gastank',
}

cfg.prices = {}

-- to hide the buy menu, set 'cfg.prices.buy' to false or an empty table.
cfg.prices.buy = {
    ['WEAPON_DRILL'] = {
        label = 'Portable Drill',
        price = 5000,
        moneyType = 'cash', -- 'cash' | 'money' | 'blackmoney'
    },
    [cfg.items.hackdevice] = {
        label = 'Hack Device',
        price = 7000,
        moneyType = 'cash', -- 'cash' | 'money' | 'blackmoney'
    },
    [cfg.items.c4] = {
        label = 'Small C4',
        price = 9000,
        moneyType = 'cash', -- 'cash' | 'money' | 'blackmoney'
    },
    [cfg.items.gastank] = {
        label = 'Gas Tank',
        price = 12000,
        moneyType = 'cash', -- 'cash' | 'money' | 'blackmoney'
    },
}

cfg.prices.locationInfo = 15000
cfg.deleteItemOnUse = true
