-- Shift: felles oppsett for kiiya_pillbox og kiiya_r68.
-- /sykehusoppsett lagrer punkter i hospital_layout.json i denne ressursen.
Config.ShiftHospitals = {
    AdminOnly = true, -- Krever ACE: shift.hospital.setup (gitt til group.admin i server.cfg).
    BedTargets = false, -- Midlertidig av: ingen «Legg deg»-target på sengene.
    StoragePed = 's_m_m_paramedic_01', -- Ped ved ambulansens utstyrslager.
    Price = 1200,
    TreatmentDuration = 30000,
    EMSLimit = 2,
    EMSWait = 600000,
    Society = 'ambulance',
    -- Avventer valg av statlig støtte. Inntekter blir trygt liggende i en
    -- vedvarende kø til RevenueMode settes til 'nav'.
    RevenueMode = 'pending',
    DebtFee = 0,
    StashSlots = 80,
    StashWeight = 200000,
    Hospitals = {
        Pillbox = { label = 'Pillbox sykehus', map = 'kiiya_pillbox' },
        route68 = { label = 'Route 68 sykehus', map = 'kiiya_r68_p' }
    }
}

Config.RespawnTimer = 10 * 60000
Config.ChargeForRevive.enabled = false -- Betales én gang via Shift ved tildeling av seng.
for id, hospital in pairs(Config.ShiftHospitals.Hospitals) do
    local location = Config.Locations[id]
    location.Blip.String = hospital.label
    location.CheckIn.Cost = Config.ShiftHospitals.Price
    location.CheckIn.Duration = Config.ShiftHospitals.TreatmentDuration
    location.CheckIn.MaxOnDuty = false -- Serverstyrt ventetid i Shift-modulen.
    location.CheckIn.PayHospital = false
    location.CheckIn.Target.label = 'Sjekk inn – 1 200 kr'
    -- Shift lager flyttbare target-punkter; de gamle punktene skal ikke opprettes.
    location.CheckIn.Enabled = false
    location.Cloakroom.Enabled = false
    location.MedicalSupplies.Enabled = false
    location.Vehicles.Enabled = false
    location.RespawnPoint.useCheckInInstead = true
end
Config.Locations.route68.RespawnPoint = {
    coords = vec3(1102.56, 2741.27, 38.39), heading = 357.74, useCheckInInstead = true
}
