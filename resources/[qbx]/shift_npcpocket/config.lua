---@class Config
Config = {}

Config.Items = {
    { name = 'money', min = 100, max = 700, account = 'cash'},
    { name = 'lockpick', min = 1, max = 4 },
    { name = 'sandwich', min = 1, max = 4 },
}

Config.CooldownTime = 10 * 60 * 1000 -- 10 minutter
Config.DispatchChance = 100 -- %
Config.AngerChance = 0 -- %

Config.DispatchMessage = 'Forsøk på lommetyveri!'

Config.BlacklistedModels = {
    [`s_m_y_cop_01`] = true,
    [`s_f_y_cop_01`] = true,
    [`s_m_y_hwaycop_01`] = true,
    [`s_m_m_paramedic_01`] = true,
    [`s_f_y_scrubs_01`] = true,
    [`s_m_m_doctor_01`] = true
}