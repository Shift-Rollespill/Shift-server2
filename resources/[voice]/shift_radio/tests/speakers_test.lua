-- Run from the repository root: lua resources/[voice]/shift_radio/tests/speakers_test.lua
local root = 'resources/[voice]/shift_radio/'
dofile(root..'shared/speaker_rules.lua')
local checks = 0
local function check(value, label) assert(value,label); checks=checks+1 end
local function point(x,y,z) return {x=x,y=y or 0,z=z or 0} end
local players = {
    [1]={coords=point(100),bucket=0}, [2]={coords=point(1),bucket=0},
    [3]={coords=point(20),bucket=0}, [4]={coords=point(1),bucket=1},
}
local radio={id='r1',channel=12.5,coords=point(0),range=8,volume=50,bucket=0}
local channels={[12.5]={[1]=true,[2]=false}}
local routes=RadioSpeakerRules.routes({radio},players,channels)
check(routes[1][2]~=nil,'A nearby player without an inventory radio hears the dropped item')
check(not routes[1][3],'Outside range must not receive audio')
check(not routes[1][4],'Routing buckets must be isolated')
check(not (routes[2] and routes[2][2]),'Never echo a player to themselves')
radio.owner=2;radio.private=true
routes=RadioSpeakerRules.routes({radio},players,channels)
check(routes[1][2]~=nil,'Owner with earpiece receives the radio')
players[3].coords=point(2)
routes=RadioSpeakerRules.routes({radio},players,channels)
check(not routes[1][3],'Earpiece prevents pocket broadcast')
radio.private=false
routes=RadioSpeakerRules.routes({radio},players,channels)
check(routes[1][3]~=nil,'Pocket radio without earpiece is audible nearby')
check(not routes[2],'A carried radio does not relay its own owner transmitting')
radio.owner=nil;radio.private=nil;radio.volume=0
check(next(RadioSpeakerRules.routes({radio},players,channels))==nil,'Volume zero is silent')
radio.volume=50
local quiet={id='quiet',channel=12.5,coords=point(0),range=8,volume=10,bucket=0}
routes=RadioSpeakerRules.routes({quiet,radio},players,channels)
check(routes[1][2].radioId=='r1','Multiple radios use strongest source, not summed audio')
check(next(RadioSpeakerRules.routes({radio},players,{}))==nil,'No channel members means no audio route')
check(RadioSpeakerRules.channel('12.50',1000)==12.5,'Decimal channels persist')
for _, n in ipairs({-1,.5,1001,math.huge}) do check(RadioSpeakerRules.channel(n,1000)==nil,'Invalid channel rejected') end
check(RadioSpeakerRules.channel(0/0,1000)==nil,'NaN channel rejected')
check(RadioSpeakerRules.volume(999)==100 and RadioSpeakerRules.volume(-1)==0,'Volume bounds')

-- Exercise the actual item callbacks with in-memory inventory, no live server.
local callbacks, events, kvp, inventories = {}, {}, {}, {
    [2]={[1]={name='radio',count=1,slot=1,metadata={custom='preserve me'}}},
    [3]={[1]={name='radio',count=1,slot=1,metadata={}}},
}
table.clone=function(t) local out={} for k,v in pairs(t) do out[k]=v end return out end
Shared={RadioItem={'radio'},MaxFrequency=1000,RestrictedChannels={[1]={type='job',name={'police'}}}}
lib={table={contains=function(t,v) for _,x in pairs(t) do if x==v then return true end end return false end},callback={register=function(name,fn) callbacks[name]=fn end}}
function GetResourceKvpInt(k) return kvp[k] or 0 end
function SetResourceKvpInt(k,v) kvp[k]=v end
function RegisterNetEvent(name,fn) events[name]=fn end
function AddEventHandler(name,fn) events[name]=fn end
function TriggerEvent() end
exports={ox_inventory={
    GetContainerFromSlot=function(_,id,slot)
        local entry=inventories[id][slot]
        return {items=inventories[entry.metadata.container] or {}}
    end,
    GetInventoryItems=function(_,id) return inventories[id] end,
    GetSlot=function(_,id,slot) return inventories[id] and inventories[id][slot] end,
    SetMetadata=function(_,id,slot,data) inventories[id][slot].metadata=data end,
},qbx_core={GetPlayer=function() return {PlayerData={job={name='civilian',onduty=false},gang={name='none'}}} end}}
setmetatable(exports, {__call=function() end})
dofile(root..'server/radio_items.lua')
local item, metadata=RadioItems.select(2,{slot=1})
local id=metadata.radioId
check(type(id)=='string' and metadata.custom=='preserve me','Assign unique identity without losing existing metadata')
check(metadata.container and metadata.size[1]==1,'Legacy radio gets an accessory pocket')
check(callbacks['shift_radio:server:accessories'](2,1)==1,'Owner can open accessory pocket')
check(not callbacks['shift_radio:server:accessories'](2,99),'Missing item cannot open pocket')
local pocketId=metadata.container
RadioItems.ensure(2,item)
check(item.metadata.container==pocketId,'Pocket identity survives repeated scans')
local _, other=RadioItems.select(3,{slot=1})
check(other.radioId~=id,'Two radio items get different identities')
local tune=callbacks['shift_radio:server:tuneItem']
check(not tune(3,id,12.5),'Cannot tune another player radio')
check(not tune(2,id,1),'Restricted channels require server job permission')
check(tune(2,id,12.5) and item.metadata.radioChannel==12.5,'Authorized tuning writes item metadata')
check(callbacks['shift_radio:server:restoreSlot'](2)==1,'Login discovers saved channel on owned radio')
inventories.drop1={[4]=item};inventories[2][1]=nil;item.slot=4
check(item.metadata.radioChannel==12.5,'Dropping item retains channel')
check(not tune(2,id,0),'Former owner cannot remotely retune dropped item')
check(callbacks['shift_radio:server:restoreSlot'](2)==nil,'Login never restores a dropped radio')
check(RadioItems.select(2)==nil,'Losing active radio does not select an unrelated item')
inventories[3][4]=item;inventories.drop1[4]=nil
RadioItems.select(3,4)
check(tune(3,id,0) and item.metadata.radioChannel==0,'New owner can turn their picked-up radio off')
check(callbacks['shift_radio:server:restoreSlot'](3)==nil,'Explicitly disconnected radios stay disconnected on login')
source=3; events['shift_radio:server:itemVolume'](id,150)
check(item.metadata.radioVolume==100,'Volume callback clamps and persists on correct item')
local clone={name='radio',count=1,slot=5,metadata=table.clone(item.metadata)};inventories[3][5]=clone
local seen={};RadioItems.ensure(3,item,seen);local cloneData=RadioItems.ensure(3,clone,seen)
check(cloneData.radioId~=id,'Legacy duplicate ids are separated')

-- Run the real snapshot service through drop -> pickup -> earpiece -> stash.
local sent, captured, time, thread, drops = {}, {}, 0, nil, {}
inventories={[1]={},[2]={},[3]={},drop1={}}
local ground={name='radio',count=1,slot=1,metadata={radioId='ground',radioChannel=12.5,radioVolume=50}}
inventories.drop1[1]=ground;drops.drop1={coords=point(0),routingBucket=0}
RadioItems.active={};RadioItems.battery=function() return 100 end
function GetResourceState() return 'started' end
function GetPlayers() return {'1','2','3'} end
function GetPlayerPed(id) return id end
function GetEntityCoords(id) return ({[1]=point(100),[2]=point(1),[3]=point(2)})[id] end
function GetPlayerRoutingBucket() return 0 end
function Player() return {state={radioChannel=0}} end
function GetGameTimer() return time end
function GetCurrentResourceName() return 'shift_radio' end
function TriggerClientEvent(name,target,data) sent[name..':'..target]=data end
function SetTimeout(_,fn) fn() end
function CreateThread(fn) thread=coroutine.create(fn) end
function Wait(ms) time=time+ms;coroutine.yield() end
json={encode=function(value)
    local function encode(v) if type(v)~='table' then return tostring(v) end local keys={} for k in pairs(v) do keys[#keys+1]=k end table.sort(keys,function(a,b)return tostring(a)<tostring(b)end) local r={} for _,k in ipairs(keys) do r[#r+1]=tostring(k)..':'..encode(v[k]) end return '{'..table.concat(r,',')..'}' end
    return encode(value)
end}
exports.ox_inventory.GetDrops=function() return drops end
exports['pma-voice']={getPlayersInRadioChannel=function() return {[1]=true} end,setRadioSpeakerRoutes=function(_,v)captured=v end,setPlayerRadio=function()end}
function GetPlayerName(id) return 'player'..id end
dofile(root..'server/roster.lua')
dofile(root..'server/speakers.lua')
local function tick() local ok,err=coroutine.resume(thread);assert(ok,err) end
tick();tick()
check(captured[1][2] and captured[1][3],'Ground radio routes to nearby players without radio items')
check(#sent['shift_radio:client:groundRadios:2']==1,'Ground model snapshot created')
inventories.drop1[1]=nil;inventories[2][1]=ground;tick()
check(#sent['shift_radio:client:groundRadios:2']==0,'Pickup removes ground model')
check(captured[1][3]~=nil,'Picked-up radio still broadcasts from pocket')
inventories[2][2]={name='radio_earpiece',count=1,slot=2,metadata={}};tick()
check(captured[1][3],'Loose earpiece does not silence a radio')
inventories[ground.metadata.container]={[1]=inventories[2][2]};inventories[2][2]=nil;tick()
check(captured[1][2] and not captured[1][3],'Inserted earpiece changes only its radio to private routing')
inventories[2][1]=nil;inventories.drop1[1]=ground;tick()
check(next(captured)==nil,'Dropped radio with attached earpiece stays silent')
inventories.drop1[1]=nil;inventories[3][1]=ground;tick()
check(captured[1][3] and not captured[1][2],'Attached accessory follows radio to its new owner')
inventories[ground.metadata.container]={};tick()
check(captured[1][2],'Removing attached earpiece restores speaker output')
inventories[3][1]=nil;inventories.drop1[1]=ground;tick()
check(captured[1][2],'Unplugged dropped radio broadcasts again')
inventories.drop1[1]=nil;inventories.stash={[1]=ground};tick()
check(next(captured)==nil,'Stashed radios do not broadcast')
print(('PASS: %d radio identity, authorization, proximity and lifecycle checks'):format(checks))

RadioItems.battery=function() return 100 end
inventories[3]={[1]={name='radio',count=1,slot=1,metadata={}}}
local owned, data=RadioItems.select(3, 1)
owned.metadata.radioChannel=12.5
check(RadioItems.canUse(3,12.5),'Owned selected radio permits voice membership')
check(not RadioItems.canUse(3,13),'Different channel cannot bypass tuning')
check(not RadioItems.canUse(4,12.5),'No radio cannot join voice')
inventories[3][1]=nil
check(not RadioItems.canUse(3,12.5),'Dropped radio cannot join voice')
print('PASS: 4 item-required voice membership checks')
