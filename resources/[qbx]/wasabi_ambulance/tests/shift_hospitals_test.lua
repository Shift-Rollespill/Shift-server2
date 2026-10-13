-- Kjør fra ressursmappen: lua tests/shift_hospitals_test.lua
-- Tester serverreglene uten å starte FiveM eller endre databasen.
local callbacks, events, threads, players, debts, receipts = {}, {}, {}, {}, {}, {}
local clock, position, duty = 700000, {}, {}
local vector = {}
vector.__sub = function(a, b) return setmetatable({ x = a.x-b.x, y = a.y-b.y, z = a.z-b.z }, vector) end
vector.__len = function(v) return math.sqrt(v.x*v.x + v.y*v.y + v.z*v.z) end
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z}, vector) end
vector3 = vec3
function vec4(x,y,z,w) return {x=x,y=y,z=z,w=w} end
vector4 = vec4
local config = assert(io.open('game/configuration/config.lua')):read('*a'):gsub('`[^`]+`', '0')
assert(load(config, 'config'))()
assert(Config.Locations.Pillbox and Config.Locations.route68, 'Begge sykehus må ligge i Config.Locations')
dofile('game/configuration/shift_hospitals.lua')
GlobalState, HospitalBeds, PlayerInjury, DeathInjury, deadPlayers = {}, {}, {}, {}, {}
function GetCurrentResourceName() return 'wasabi_ambulance' end
function GetGameTimer() return clock end
function GetPlayerPed(src) return players[src] and src or 0 end
function GetEntityCoords(src) return position[src] or vec3(0,0,0) end
function GetPlayers() local all = {} for src in pairs(players) do all[#all+1]=tostring(src) end return all end
function GetPlayerName(src) return players[src] and 'Pasient' or nil end
function GetPlayerRoutingBucket() return 0 end
function IsPlayerAceAllowed() return false end
function TriggerClientEvent() end
function CreateThread(fn) threads[#threads+1]=fn end
function Wait() coroutine.yield() end
function RegisterNetEvent(name, fn) events[name]=fn end
function AddEventHandler(name, fn) events[name]=fn end
function LoadResourceFile() return nil end
function SaveResourceFile() return true end
function Player() return {state={set=function() end}} end
json = {encode=function() return '{}' end, decode=function() return {} end}
lib = {callback={register=function(name, fn) callbacks[name]=fn end}}
exports = {
    qbx_core = {GetPlayer=function(_,src) return players[src] end},
    ox_inventory = {RegisterStash=function() end}
}
MySQL = {
    query={await=function() return {} end},
    scalar={await=function(_,values) return debts[values[1]] or 0 end},
    transaction={await=function(queries)
        debts[queries[1].values[1]]=queries[1].values[2]
        receipts[#receipts+1]=queries[2].values
        return true
    end}
}
local function player(src, bank, cash, ems)
    position[src]=vec3(312.897,-583.534,43.22)
    local money={bank=bank,cash=cash}
    players[src]={PlayerData={citizenid='citizen'..src,job={name=ems and 'ambulance' or 'unemployed',onduty=ems}},Functions={
        GetMoney=function(account) return money[account] end,
        RemoveMoney=function(account,amount) if money[account]<amount then return false end money[account]=money[account]-amount return true end,
        AddMoney=function(account,amount) money[account]=money[account]+amount return true end,
        SetMetaData=function() end
    }}
    return money
end
dofile('game/server/shift_hospitals.lua')
threads[1]() -- Tabeller, oppsett og senger.
local checkin=callbacks['wasabi_ambulance:shiftCheckIn']
local complete=callbacks['wasabi_ambulance:shiftComplete']
local lie=callbacks['wasabi_ambulance:shiftLieDown']
local function release(src) source=src events['wasabi_ambulance:shiftRelease']() end
local money=player(1,1000,400)
assert(checkin(1,'Pillbox',false))
assert(money.bank==0 and money.cash==200, 'Bank brukes først, så kontanter')
assert(debts.citizen1==0 and #receipts==1)
assert(not checkin(1,'Pillbox',false) and #receipts==1, 'Ingen dobbel belastning')
assert(not complete(1), 'Kan ikke fullføre før 30 sekunder')
position[1]=HospitalBeds.Pillbox[1].coords
clock=clock+30001
assert(complete(1), 'Behandling fullføres på reservert seng')
assert(not complete(1), 'Fullføring kan bare gjøres én gang')
release(1)
assert(not checkin(1,'ukjent',false), 'Ukjent sykehus avvises')
player(2,0,0)
assert(checkin(2,'Pillbox',false))
assert(debts.citizen2==1200, 'Manglende penger blir gjeld')
release(2)
clock=clock+3000
local nextMoney=player(2,2400,0)
assert(checkin(2,'Pillbox',false))
assert(nextMoney.bank==0 and debts.citizen2==0, 'Neste besøk betaler gammel gjeld og ny innsjekking')
release(2)
player(3,10000,0)
position[3]=vec3(0,0,0)
assert(not checkin(3,'Pillbox',false), 'Innsjekking krever resepsjonsnærhet')
position[3]=HospitalBeds.Pillbox[1].coords
assert(lie(3,'Pillbox',1), 'Vanlig liggeplass er tilgjengelig')
assert(not complete(3), 'Vanlig liggeplass gir ikke behandling')
assert(players[3].Functions.GetMoney('bank')==10000, 'Vanlig liggeplass er gratis')
release(3)
player(4,1200,0)
assert(not checkin(4,'Pillbox',true), 'Levende spillere kan ikke bruke respawn')
deadPlayers[4]=true ShiftDeathStarted[4]=clock
assert(not checkin(4,'Pillbox',true), 'Respawn krever ti minutters venting')
clock=clock+600001
position[4]=vec3(1101.15,2724.91,38.17)
assert(checkin(4,'Pillbox',true))
assert(ShiftReservedBed(4,'route68'), 'Respawn velger nærmeste sykehus på serveren')
release(4)
-- Fulle senger gir kø, uten betaling før en seng faktisk er ledig.
for src=20,22 do
    player(src,0,0)
    position[src]=HospitalBeds.Pillbox[src-19].coords
    assert(lie(src,'Pillbox',src-19))
end
player(23,1200,0)
local beforeQueue=#receipts
assert(checkin(23,'Pillbox',false))
assert(not ShiftReservedBed(23,'Pillbox') and #receipts==beforeQueue)
release(20)
local queueThread=coroutine.create(threads[2])
assert(coroutine.resume(queueThread))
assert(coroutine.resume(queueThread))
assert(ShiftReservedBed(23,'Pillbox') and #receipts==beforeQueue+1, 'Ledig seng tildeles neste pasient')
release(21) release(22) release(23)
-- Databasefeil skal refundere penger og frigjøre sengen.
local normalTransaction=MySQL.transaction.await
MySQL.transaction.await=function() return false end
local refunded=player(30,1000,200)
assert(checkin(30,'Pillbox',false))
assert(refunded.bank==1000 and refunded.cash==200 and not ShiftReservedBed(30,'Pillbox'))
MySQL.transaction.await=normalTransaction
for src=10,12 do player(src,0,0,true) end
player(5,1200,0)
local receiptCount=#receipts
assert(checkin(5,'Pillbox',false))
assert(not ShiftReservedBed(5,'Pillbox') and #receipts==receiptCount, 'Tre helsepersonell gir venting uten belastning')
clock=clock+600001
assert(coroutine.resume(queueThread))
assert(ShiftReservedBed(5,'Pillbox'), 'NPC-lege blir tilgjengelig etter ti minutter med tre helsepersonell')
release(5)
Config.ShiftHospitals.AdminOnly=true
assert(not callbacks['wasabi_ambulance:shiftSetupAllowed'](1), 'AdminOnly krever ACE')
Config.ShiftHospitals.AdminOnly=false
assert(callbacks['wasabi_ambulance:shiftSetupAllowed'](1), 'Oppsettsmenyen er åpen i utviklingsperioden')
print('OK: betaling, gjeld, nærhet, respawn, EMS-grense, liggeplasser og oppsettstilgang')
