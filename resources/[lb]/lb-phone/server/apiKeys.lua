-- Webhook for instapic posts, recommended to be a public channel
INSTAPIC_WEBHOOK = nil
-- Webhook for birdy posts, recommended to be a public channel
BIRDY_WEBHOOK = nil

-- Discord webhook or API key for server logs
-- We recommend Fivemanage for logs
-- Use code "LBPHONE25" at https://refer.fivemanage.com/lb for 25% off forever
-- Affiliate link - purchases made through this link will give us a commission at no extra cost to you
LOGS = {
    Default = "https://discord.com/api/webhooks/1501281380200349858/E0tbUk038uYxDC-1lBM4uwg7FUr625U90LdjS63PdxJ8Efzx27q50x-tm4zTUnJvlNUB", -- set to false to disable
    Calls = "https://discord.com/api/webhooks/1501281484101648515/_SgJ5TStH4oZsaPCnlKbn0JsBTmJae3kFWzpLXczJaTZMpkXcWsf9ypguw279qk67vd8",
    Messages = "https://discord.com/api/webhooks/1501281575109922846/0uAbB2mT_GEzn6Y1CWdSdqj0V9qI_4uwF8hwRwe_JFXux9-d2sVqYu2VIO_h1YJUDAdm",
    InstaPic = "https://discord.com/api/webhooks/1501281650703601684/qZXc6HElxdou_SYFqHnTV7BWPIDgg7ozq5Ekj54NGEL_4T_6l5sPzPXKVkhKhBSKGaoi",
    Birdy = "https://discord.com/api/webhooks/1501281766923571210/5ki-Qt8ZKzAPs4EOW9pTGe3U5Zv1Xm2b4wMMQuG0v3tksWqb2lnp2lykpKsm6fs6dQyT",
    YellowPages = "https://discord.com/api/webhooks/1501281838797291662/WI5eAc-zKcEjPSc-ESp77sv462zX7W4YmHloZOt-0am3SDEJWfla2iAQ7pHs1ccDAIbg",
    Marketplace = "https://discord.com/api/webhooks/1501282124689313974/krP5-Z2X8Xr94jC2N9b5xDFhmq1L_GJPcbsTcpmsLKJXTTw9pNrrLFElUBACDhQZIcoo",
    Mail = "https://discord.com/api/webhooks/1501282177441337445/XWN4y6LZL4x7vfFB8rMGtMysddFmpiC4-70btSqF9aQnPDrTelo6XBsETRZSfm6NrCtD",
    Wallet = "https://discord.com/api/webhooks/1501282251311288461/zbFx2V9cP1FB2XH300G9nHuahwzlRRKQK4mxViUa8T2u-Mezg45d8A4lRttymSnSKr1I",
    DarkChat = "https://discord.com/api/webhooks/1501282300233777314/nee5jRftI78_BUaOnwxjxYzklq1QZV3rTpjf-n98mMFIw4jw5V5ghjuqwYQUgrCcJp0F",
    Services = "https://discord.com/api/webhooks/1501282350104051784/Boqj1LjZkESThHyRv-xDJJCeA7d2XtxWVjdQU2EUaKr5HaY6pG2bViE75naVldc7eL0A",
    Crypto = "https://discord.com/api/webhooks/1501282411902664766/za8Auve4R7oUu3eDgPDq9CIqewEbj5i0Ey2c50rKq3f-Uewlry-wGK_xMXRQpzOKqmve",
    Trendy = "https://discord.com/api/webhooks/1501282460305068193/dmykWA1mHllY1zdj6VeeYMtKSc6e1ajqPVPHEeWNduybKRP08JzAY_wZX29cadDO5h2E",
    Uploads = "https://discord.com/api/webhooks/1501282523328544859/8pVUI9E2wxt7nFX5QQS44L24J-uXzWqkmaKKHs4w8N-4I2CGDQn0lcK3lbmToY-gWADU" -- all camera uploads will go here
}

DISCORD_TOKEN = nil -- you can set a discord bot token here to get the players discord avatar for logs

-- Set your API keys for uploading media here.
-- Please note that the API key needs to match the correct upload method defined in Config.UploadMethod.
-- The default and recommended upload method is Fivemanage
-- Use code "LBPHONE25" at https://refer.fivemanage.com/lb for 25% off forever
-- Affiliate link - purchases made through this link will give us a commission at no extra cost to you
-- A video tutorial for how to set up Fivemanage can be found here: https://www.youtube.com/watch?v=y3bCaHS6Moc
API_KEYS = {
    Video = "j3KX5him3lPOc4kGgVWn83i3NMB9tDwq",
    Image = "VLUyBHqio286tzJNjMZwml3aJVAtocre",
    Audio = "kviuV5vdr6iA1WiXpaoQ9xjvtZhOlVuF",
}

-- Here you can set your credentials for Config.DynamicWebRTC
-- This is needed if video calls or InstaPic live streams are not working
-- You can get your credentials from https://dash.cloudflare.com/?to=/:account/realtime/turn/overview
WEBRTC = {
    TokenID = nil,
    APIToken = nil,
}

-- Cloudflare Realtime SFU credentials for Config.VideoStream.RealtimeSFU
-- Create an application at https://dash.cloudflare.com/?to=/:account/realtime/sfu
CLOUDFLARE_REALTIME = {
    AppID = "APP_ID_HERE",
    AppSecret = "APP_SECRET_HERE",
}
