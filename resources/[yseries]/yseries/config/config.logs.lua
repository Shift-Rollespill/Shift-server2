Config = Config or {}

Config.Logs = {}         -- The webhook that will be used to send the posts to the discord channel.
Config.Logs.Timeout = 60 -- The amount of time in seconds that the logs will be queued before being sent to the discord channel.
Config.Logs.Webhooks = {
    -- Logs webhooks are moved in - `server\apiKeys.lua`
}

Config.Logs.Avatars = { -- The avatar for the bot that will be used to send the posts to the discord channel.
    ['instashots'] = 'https://discord.com/api/webhooks/1386461980227010790/Cby2w_13K4WoEzAkvcGkwJ15L0ludjiY27a6LYKuReic_D7oxXm8x-CbKNUN_vbgucCC',
    ['instashots_posts'] = 'https://discord.com/api/webhooks/1386462176331563071/l11pLQTjx-x42uixWYmQjQCRvyeI4qQGT54QFFqn46W43TMZJcSLC5Vi0hqrCJdm9m2P',
    ['instashots_messages'] = 'https://discord.com/api/webhooks/1386462176331563071/l11pLQTjx-x42uixWYmQjQCRvyeI4qQGT54QFFqn46W43TMZJcSLC5Vi0hqrCJdm9m2P',
    ['y'] = 'https://discord.com/api/webhooks/1386462272922194060/nPblK4fnnu-7DF7280--mr1x6vCnit0Y7E5_4EQyNhlS0PYC9HdyRs0pJ3-_ryMc84kB',
    ['y_posts'] = 'https://discord.com/api/webhooks/1386462346217787493/MY-wMBWkYL_oeu5gf6Ke71vwfoWKGUmjpB7Yp9cr7X-_4jHFle8BKaXWfd2zRVJVvhts',
    ['y_messages'] = 'https://discord.com/api/webhooks/1386462346217787493/MY-wMBWkYL_oeu5gf6Ke71vwfoWKGUmjpB7Yp9cr7X-_4jHFle8BKaXWfd2zRVJVvhts',
    ['ypay'] = 'https://discord.com/api/webhooks/1386462395236352110/N5BV7Y6lbH-oeqoJ88DzKRAbRLhGa2MlTyi6Xe9ve0Buu0HmUwR8I-u-4-Ug2lCpR06_',
    ['ybuy'] = 'https://discord.com/api/webhooks/1386462444779737320/dIWckz_Kw9Edt9FGeHyaUYSgGaQwl_EYc7iQvOvyz6av5LyhkchfwRI1obZ4-BGH01NX',
    ['companies'] = 'https://discord.com/api/webhooks/1386462568113246218/GYgldyRh2JUpGMb-QkmR03Wc9jZ81kT_eXBhKAYkNb19bNgtOy3UgIZ3ZbuJOcrLio33',
    ['phone'] = 'https://discord.com/api/webhooks/1386462616783687750/fFbeNUKG18zrWmtzf-8hnZgSwS78CG_3dar9XCt2iuTChceyOx2kRoydFkrV41BbDqfc',
    ['messages'] = 'https://discord.com/api/webhooks/1386462670261063831/jbJ2ZsKvMEF6UqiKh-OnRBucNmAjwpXCkL4YhfHP3bP4lRTb1qSsff05cm4beKtIvZpF',
    ['darkchat'] = 'https://discord.com/api/webhooks/1386462819020574780/orZ0hZ6YMnvtczdIsmc5PN4d7vkMtxHFW1IhNV3L-WwNews-fYRTLEMgMYkpFiAE6qJw',
    ['special'] = 'https://discord.com/api/webhooks/1386462819020574780/orZ0hZ6YMnvtczdIsmc5PN4d7vkMtxHFW1IhNV3L-WwNews-fYRTLEMgMYkpFiAE6qJw',
}

Config.Logs.Colors = { -- https://www.spycolor.com/
    ['instashots'] = 15884387,
    ['instashots_posts'] = 15884387,
    ['instashots_messages'] = 15884387,
    ['companies'] = 1940464,
    ['default'] = 14423100,
    ['ybuy'] = 15020857,
    ['ypay'] = 431319,
    ['y'] = 1940464,
    ['y_posts'] = 1940464,
    ['y_messages'] = 1940464,
    ['phone'] = 009966,
    ['messages'] = 0x1388d6,
    ['darkchat'] = 0x128b7d,
    ['special'] = 0xFF0000, -- Red color for special monitoring
}
