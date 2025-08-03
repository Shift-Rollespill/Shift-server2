['bt_c4'] = {
    label = 'Small C4 (Bank Truck)',
    weight = 500,
    stack = true,
    close = true,
    consume = 0,
    description = 'Compact explosive for bank truck operations',
    client = {
        event = 'rm_banktruck:client:itemUsed',
    },
},
['bt_hackdevice'] = {
    label = 'Hack Device (Bank Truck)',
    weight = 250,
    stack = true,
    close = true,
    consume = 0,
    description = 'Device for bypassing bank truck security',
    client = {
        event = 'rm_banktruck:client:itemUsed',
    },
},
['bt_gastank'] = {
    label = 'Gas Tank (Bank Truck)',
    weight = 750,
    stack = true,
    close = true,
    consume = 0,
    description = 'Lethal gas that eliminates truck guards',
    client = {
        event = 'rm_banktruck:client:itemUsed',
    },
},