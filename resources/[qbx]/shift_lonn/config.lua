Config = {}

Config.Webhook = {
    enabled = true,
    url = 'https://discord.com/api/webhooks/1384618567760089128/cxMUgzvnTGIE-y61NxY43euFnQrb_cfb8i7TSZ9mHFW0gdtghhAZ-v0flc34JMjc5TTE', 
    name = 'Lønnssystem',
    color = 16777215 
}


Config.Lonningspunkt = {
    enabled = true,
    coords = vec3(-1082.28, -247.6, 37.76),
    heading = 208.64,
    usePed = false,
    pedModel = `s_m_m_highsec_01`,
    useProp = false,
    propModel = `prop_atm_01`
}

Config.AllowedJobs = {
    ['police'] = false,
    ['government'] = true,
}
