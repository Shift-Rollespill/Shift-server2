-- Exercise the actual initialization and connection functions without FiveM natives.
local file = assert(io.open('resources/[voice]/shift_radio/client/function.lua', 'r'))
local code = file:read('*a'); file:close()
local first = assert(code:find('function Radio:Init(data)', 1, true))
local last = assert(code:find('function Radio:doRadioCheck', first, true))
Radio = {userData={},RadioChannel=0,recomended={}}
QBX = {PlayerData={}}
local connected = false
lib = {table={contains=function() return false end},callback={await=function() return true end}}
Shared = {RestrictedChannels={}}
exports = {['pma-voice']={setVoiceProperty=function() end,setRadioChannel=function() connected=true end}}
function TriggerServerEvent() end
function SetResourceKvp() end
json = {encode=function() return '{}' end}
table.clone = function(t) local out={} for k,v in pairs(t) do out[k]=v end return out end
function Radio:SetDefaultData(id) self.userData[id]={name='Test',favourite={},enableClicks=true} end
function Radio:doRadioCheck() end
function Radio:Notify(message) self.notice=message end
function Radio:connectSound() end
assert(load(code:sub(first,last-1)))()
Radio:connecttoradio(12)
assert(not connected and Radio.notice, 'Missing player data must stop connection without crashing')
QBX.PlayerData={citizenid='unique-character',job={name='police',onduty=true},gang={name='none'},charinfo={firstname='Test',lastname='Player'}}
Radio.activeRadioId='radio-1'
Radio:connecttoradio(12)
assert(connected and Radio.userData['unique-character'], 'Connection must initialize settings before reading name')
assert(Radio.identifier=='unique-character', 'Use the Qbox character identity')
Radio.userData={ [1]={name='Saved',favourite={},enableClicks=false} }
QBX.PlayerData.cid=1
assert(Radio:Init())
assert(Radio.userData['unique-character'].name=='Saved' and not Radio.userData['unique-character'].enableClicks, 'Preserve legacy preferences')
print('PASS: 4 client initialization regression checks')
