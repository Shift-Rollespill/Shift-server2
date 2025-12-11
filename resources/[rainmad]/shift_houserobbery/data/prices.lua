-- to hide the buy menu, set 'cfg.buy' to false or an empty table
cfg.buy = {
    ['WEAPON_WELD'] = {
        label = 'Portable Weld',
        price = 5000,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
    },
}

-- to hide the entire sell menu, set 'cfg.sell' to false or an empty table
-- to hide the sell option for a specific item but keep its trade option, remove or set the item's 'price' field to nil or false
-- to hide the trade option for a specific item but keep its sell option, remove or set the item's 'tradeItems' field to nil or false
cfg.sell = {
    ['gold_watch'] = {
        label = 'Gold Watch',
        price = 1900,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
    },
    ['stolen_micro_01'] = {
        label = 'Classic Microwave',
        price = 1450,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 3,
            },
        },
    },
    ['stolen_micro_02'] = {
        label = 'Modern Microwave',
        price = 1550,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 3,
            },
        },
    },
    ['stolen_vcr_01'] = {
        label = 'VCR Player',
        price = 1150,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 1,
            },
        },
    },
    ['stolen_tv_03'] = {
        label = 'CRT Television',
        price = 1350,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 4,
            },
        },
    },
    ['stolen_tv_flat_03'] = {
        label = 'LED Television',
        price = 2650,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 4,
            },
        },
    },
    ['stolen_console_01'] = {
        label = 'Gaming Console',
        price = 1750,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
    ['stolen_mp3_dock'] = {
        label = 'Music Dock',
        price = 1200,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 1,
            },
        },
    },
    ['stolen_kettle_01'] = {
        label = 'Electric Kettle',
        price = 1150,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 1,
            },
        },
    },
    ['stolen_toaster_01'] = {
        label = 'Classic Toaster',
        price = 1100,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 1,
            },
        },
    },
    ['stolen_toaster_02'] = {
        label = 'Modern Toaster',
        price = 1150,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 1,
            },
        },
    },
    ['stolen_boombox_01'] = {
        label = 'Portable Boombox',
        price = 2250,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
    ['stolen_laptop_01a'] = {
        label = 'Laptop',
        price = 3850,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
    ['stolen_tv_flat_01'] = {
        label = 'Smart Television',
        price = 3950,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 4,
            },
        },
    },
    ['stolen_telescope_01'] = {
        label = 'Astronomy Telescope',
        price = 2600,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
    ['stolen_mixer_01'] = {
        label = 'Stand Mixer',
        price = 1400,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
    ['stolen_kscales_01'] = {
        label = 'Digital Scales',
        price = 1200,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 1,
            },
        },
    },
    ['stolen_printer_01'] = {
        label = 'All-in-One Printer',
        price = 2500,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
    ['stolen_monitor_01'] = {
        label = 'LCD Monitor',
        price = 4250,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
    ['stolen_mmaudio_01'] = {
        label = 'Audio System',
        price = 1550,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
    ['stolen_tapeplayer_01'] = {
        label = 'Radio Cassette Player',
        price = 1150,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 1,
            },
        },
    },
    ['stolen_hairdryer_01'] = {
        label = 'Professional Hair Dryer',
        price = 2100,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 1,
            },
        },
    },
    ['stolen_coffemac_02'] = {
        label = 'Coffee Maker',
        price = 1300,
        moneyType = 'cash', -- 'cash' | 'money' | 'black_money'
        tradeItems = {
            ['steel'] = {
                label = 'Steel',
                quantity = 2,
            },
        },
    },
}
