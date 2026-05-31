Webhooks = {}

-- If migrating from v1.6.6 or older, copy your old webhook URLs into these existing categories.
-- They are only used when "discord" is selected in config.lua log types.
Webhooks.SelfService = ""
Webhooks.Orders = ""
Webhooks.TabletTuning = ""
Webhooks.Servicing = ""
Webhooks.Invoices = ""
Webhooks.Mechanic = "" -- mechanic management/employees events
Webhooks.Admin = ""

-- New central logger webhook categories.
Webhooks.Shop = "" -- mechanic shop item purchases
Webhooks.Nitrous = "" -- nitrous install/refill events
Webhooks.Repair = "" -- self-service repair purchases
Webhooks.Duty = "" -- mechanic duty toggles
Webhooks.VehicleData = "" -- vehicle data/statebag security warnings
Webhooks.Security = "" -- general security warnings

-- Customise Discord webhook
Webhooks.DiscordSettings = {
  username = "JG Mechanic Webhook",
  avatarUrl = "https://forum.cfx.re/user_avatar/forum.cfx.re/jgscripts/288/3621910_2.png",
  webhooks = Webhooks,
  colors = {
    success = 0x2ecc71,
    danger = 0xe74c3c,
    warning = 0xf1c40f,
    debug = 0x3498db,
    default = 0xff6700
  }
}
