-- Run from the repository root: lua resources/[voice]/shift_radio/tests/multichannel_test.lua
-- Several channels per radio: item callbacks, receive-only audio routes and the channel lists.
local root = 'resources/[voice]/shift_radio/'
local checks = 0
local function check(value, label) assert(value, label); checks = checks + 1 end

local callbacks, events, kvp, sent, captured = {}, {}, {}, {}, {}
local inventories = {
    [1] = {[1] = {name='radio',count=1,slot=1,metadata={}}},
    [2] = {[1] = {name='radio',count=1,slot=1,metadata={}}},
    [3] = {},
}
local jobs = { [1] = {name='police',onduty=true}, [2] = {name='civilian',onduty=false}, [3] = {name='civilian',onduty=false} }
local chars = { [1] = {firstname='Ivan',lastname='Hansen'}, [2] = {firstname='Øyvind',lastname='Berg'}, [3] = {firstname='Per',lastname='Olsen'} }
local txState = { [1] = 0, [2] = 0, [3] = 0 }
local time = 0
table.clone = function(t) local out = {} for k, v in pairs(t) do out[k] = v end return out end
Shared = { RadioItem={'radio'}, MaxFrequency=1000, MaxChannels=3, OverlayMaxRows=5,
    RestrictedChannels={[1]={type='job',name={'police'}}}, BlipColours={[3]='#5DB6E5'}, NoCallsignColour='#8A939C' }
lib = { table={contains=function(t,v) for _, x in pairs(t) do if x == v then return true end end return false end},
    callback={register=function(name, fn) callbacks[name] = fn end} }
function GetResourceKvpInt(k) return kvp[k] or 0 end
function SetResourceKvpInt(k, v) kvp[k] = v end
function RegisterNetEvent(name, fn) events[name] = fn end
function AddEventHandler(name, fn) events[name] = fn end
function TriggerEvent() end
function GetGameTimer() return time end
function GetPlayerName(id) return 'player' .. id end
function GetResourceState() return 'started' end
function GetPlayers() return {'1','2','3'} end
function GetPlayerPed(id) return id end
function GetEntityCoords(id) return ({[1]={x=0,y=0,z=0},[2]={x=3,y=0,z=0},[3]={x=500,y=0,z=0}})[id] end
function GetPlayerRoutingBucket() return 0 end
function Player(id) return {state={radioChannel=txState[id]}} end
function GetCurrentResourceName() return 'shift_radio' end
function TriggerClientEvent(name, target, data) sent[name .. ':' .. target] = data end
function SetTimeout(_, fn) fn() end
function CreateThread() end
json = { encode = function(value)
    local function encode(v) if type(v) ~= 'table' then return tostring(v) end local keys = {} for k in pairs(v) do keys[#keys+1] = k end table.sort(keys, function(a, b) return tostring(a) < tostring(b) end) local r = {} for _, k in ipairs(keys) do r[#r+1] = tostring(k) .. ':' .. encode(v[k]) end return '{' .. table.concat(r, ',') .. '}' end
    return encode(value)
end }
local members = {}
exports = setmetatable({
    ox_inventory = {
        GetContainerFromSlot = function() return {items={}} end,
        GetInventoryItems = function(_, id) return inventories[id] end,
        GetSlot = function(_, id, slot) return inventories[id] and inventories[id][slot] end,
        SetMetadata = function(_, id, slot, data) inventories[id][slot].metadata = data end,
        GetDrops = function() return {} end,
    },
    qbx_core = { GetPlayer = function(_, id) return {PlayerData={job=jobs[id],gang={name='none'},charinfo=chars[id]}} end },
    shift_dutygps = { getCallsignInfo = function(_, id) if id == 1 then return {callsign='S-32', colour=3} end end },
    ['pma-voice'] = {
        getPlayersInRadioChannel = function(_, channel) return members[channel] or {} end,
        setRadioSpeakerRoutes = function(_, routes) captured = routes end,
        setPlayerRadio = function() end,
    },
}, {__call = function() end})

dofile(root .. 'shared/speaker_rules.lua')
dofile(root .. 'server/radio_items.lua')
dofile(root .. 'server/roster.lua')
dofile(root .. 'server/speakers.lua')
RadioItems.battery = function() return 100 end

local _, meta1 = RadioItems.select(1, {slot=1})
local _, meta2 = RadioItems.select(2, {slot=1})
local id1, id2 = meta1.radioId, meta2.radioId
local add, remove, setTx = callbacks['shift_radio:server:addChannel'], callbacks['shift_radio:server:removeChannel'], callbacks['shift_radio:server:setTx']
local item1 = inventories[1][1]

-- Item callbacks --------------------------------------------------------------
local ok, state = add(1, id1, 50)
check(ok and state.tx == 50 and #state.rx == 0, 'First channel becomes the transmit channel')
ok, state = add(1, id1, 28)
check(ok and state.tx == 50 and state.rx[1].channel == 28, 'Second channel is receive-only')
ok, state = add(1, id1, 112.5)
check(ok and #state.rx == 2, 'Third channel is receive-only')
local okFull, reason = add(1, id1, 7)
check(not okFull and reason == 'full', 'A radio holds at most three channels')
local okDup, why = add(1, id1, 28)
check(not okDup and why == 'already', 'The same channel cannot be added twice')
check(not add(2, id1, 9), 'Another player cannot add channels to my radio')
local okR, whyR = add(2, id2, 1)
check(not okR and whyR == 'restricted', 'Restricted channels are checked for receive-only too')
ok, state = setTx(1, id1, 28)
check(ok and state.tx == 28 and state.rx[1].channel == 50, 'Switching TX swaps the old transmit channel into receive')
check(item1.metadata.radioChannel == 28, 'Transmit channel is saved on the item')
check(RadioItems.canUse(1, 28) and not RadioItems.canUse(1, 50), 'Only the transmit channel passes the pma-voice join check')
events['shift_radio:server:channelVolume'](nil)
source = 1; events['shift_radio:server:channelVolume'](id1, 112.5, 250)
local rxVolume
for _, entry in ipairs(RadioItems.rx(item1.metadata)) do if entry.channel == 112.5 then rxVolume = entry.volume end end
check(rxVolume == 100, 'Receive channel volume is clamped and saved per channel')
ok, state = remove(1, id1, 28)
check(ok and state.tx == 50 and #state.rx == 1, 'Leaving the transmit channel promotes a receive channel')
ok, state = remove(1, id1, 112.5)
check(ok and state.tx == 50 and #state.rx == 0, 'Leaving a receive channel keeps the transmit channel')
check(callbacks['shift_radio:server:tuneItem'] and true, 'Legacy single-channel tuning still exists')
item1.metadata.radioRx = {{channel=50,volume=10},{channel='x'},{channel=3,volume=20},{channel=4},{channel=5}}
local cleaned = RadioItems.rx(item1.metadata)
check(#cleaned == 2 and cleaned[1].channel == 3, 'Malformed, duplicate and extra receive entries are dropped on read')

-- Audio routes -----------------------------------------------------------------
item1.metadata.radioChannel = 50; item1.metadata.radioRx = {{channel=28,volume=60}}
inventories[2][1].metadata.radioChannel = 28
txState[1], txState[2] = 50, 28
members = { [50] = {[1]=false}, [28] = {[2]=false} }
RadioItems.active[1], RadioItems.active[2] = id1, id2
events['shift_radio:speakers:refresh']()
check(captured[2] and captured[2][1] and captured[2][1].private, 'Player 2 talking on 28 reaches player 1 privately on their receive channel')
check(captured[2][1].volume == .6, 'Receive route uses that channel volume')
check(captured[2][1].range > 1000, 'Private routes do not drop out while the owner moves')
check(not (captured[2] and captured[2][3]), 'Far away players do not hear receive channels')

-- Channel lists ------------------------------------------------------------------
local list1 = sent['shift_radio:client:roster:1']
check(list1 and #list1 == 2 and list1[1].channel == 50 and list1[1].tx, 'Lists come transmit channel first')
check(list1[2].channel == 28 and not list1[2].tx, 'Receive channel listed as RX')
local onRx = list1[2].members
check(#onRx == 2, 'Channel 28 lists the transmitter and the listener')
local me
for _, m in ipairs(onRx) do if m.id == 1 then me = m end end
check(me and me.name == 'Hansen. I' and me.callsign == 'S-32' and me.colour == '#5DB6E5', 'Name is "Etternavn. F", callsign and blip colour from shift_dutygps')
local other
for _, m in ipairs(onRx) do if m.id == 2 then other = m end end
check(other.name == 'Berg. Ø' and other.callsign == nil and other.colour == '#8A939C', 'No callsign gives grey and keeps the first letter of non-ASCII names')
check(sent['shift_radio:client:roster:3'] == nil, 'Players without a radio get no lists')
events['pma-voice:radioTalkingChanged'](2, 28, true)
local talking
for _, m in ipairs(sent['shift_radio:client:roster:1'][2].members) do if m.id == 2 then talking = m.talking end end
check(talking == true and sent['shift_radio:client:roster:1'][2].members[1].id == 2, 'Talking player is marked and sorted first')
events['pma-voice:radioTalkingChanged'](2, 28, false)
for _, m in ipairs(sent['shift_radio:client:roster:1'][2].members) do if m.id == 2 then talking = m.talking end end
check(talking == false, 'Releasing push-to-talk clears the mark')
RadioItems.active[1] = nil
events['shift_radio:speakers:refresh']()
check(#sent['shift_radio:client:roster:1'] == 0, 'A player who stops using the radio gets an empty list')
check(RadioRoster.formatName('Ola', '') == 'Ola' and RadioRoster.formatName('', 'Nordmann') == 'Nordmann', 'Half-empty names still show')

print(('PASS: %d multi-channel item, audio route and channel list checks'):format(checks))
