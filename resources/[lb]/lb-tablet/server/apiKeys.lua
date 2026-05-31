-- Set your API keys for uploading media here.
-- Please note that the API key needs to match the correct upload method defined in Config.UploadMethod.
-- The default and recommended upload method is Fivemanage
-- Use code "LBPHONE25" for 25% off - forever
-- You can get your API keys from https://refer.fivemanage.com/lb
-- Affiliate link - purchases made through this link will give us a commission at no extra cost to you
-- A video tutorial for how to set up Fivemanage can be found here: https://www.youtube.com/watch?v=y3bCaHS6Moc
API_KEYS = {
    Video = "GvZ9w0hZMmzJcUzlxE9bZ5PKOGD9pzF8",
    Image = "K3Ak8tmsKSFuvQhIk53c4iKdCRQfaBLF",
    Audio = "f7E62chbmYmwwDTnP8mZxCaXjmuoevyu",
}

-- Discord webhook or API key for server logs
-- We recommend Fivemanage for logs
-- Use code "LBPHONE25" at https://refer.fivemanage.com/lb for 25% off forever
-- Affiliate link - purchases made through this link will give us a commission at no extra cost to you
LOG_WEBHOOKS = {
    Default = "https://discord.com/api/webhooks/1501605329430118452/RRywl64EDejtRhd55wG5LNeXq44WPlp1bVRnm-zeaHLYMhzRapWBDoNXTEPHLYUqYnCJ", -- set to false to disable
    Police = "https://discord.com/api/webhooks/1501605414163447868/zgroAqiprV2oXh4XeMeWeM6_OfqP6eTY5wk9sw1Gu_aQrXWFj4S06Zthjugn0cmoxCFS",
    Ambulance = "https://discord.com/api/webhooks/1501605475026862151/Z8cDYxpyBvYXUmZ5P2owEzCOgDLAzUqioRVDDGqEc_s-P0tJaN2yExgJeD0HRMnNDENc",
    Dispatch = "https://discord.com/api/webhooks/1501605594786697339/xR7UtpQErstS81FNZ-Ys9_uKB30oTmj0TeAU4z8jAgyzXr7b9thzc3pJ7l2dL0lyzabA"
}

DISCORD_TOKEN = nil -- you can set a discord bot token here to get the players discord avatar for logs

-- Here you can set your credentials for Config.DynamicWebRTC
-- You can get your credentials from https://dash.cloudflare.com/?to=/:account/realtime/turn/overview
WEBRTC = {
    TokenID = nil,
    APIToken = nil,
}
