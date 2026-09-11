local handlers, callbacks, api = {}, {}, {}
local focus, keep, sent, closed
package.preload['config.shared'] = function() return {licenses={}} end
exports = setmetatable({ox_inventory={displayMetadata=function()end}}, {__call=function(_,name,fn)api[name]=fn end})
lib={callback={register=function()end}}
function RegisterNetEvent(name,fn) handlers[name]=fn end
function AddEventHandler(name,fn) handlers[name]=fn end
function RegisterNUICallback(name,fn) callbacks[name]=fn end
function SetNuiFocus(a,b) focus={a,b} end
function SetNuiFocusKeepInput(a) keep=a end
function SendNUIMessage(data) sent=data end
function GetInvokingResource() return 'shift_accesscard' end
function GetCurrentResourceName() return 'shift_idcard' end
function TriggerEvent(name) closed=name end
assert(loadfile('resources/[qbx]/shift_idcard/main/client.lua'))()
assert(api.ShowAccessDocument({action='showCertificate',certificate={}}))
assert(focus[1] and focus[2] and keep)
assert(not api.ShowAccessDocument({action='show'}))
callbacks.closeIdCard({},function()end)
assert(not focus[1] and not keep and closed=='shift_idcard:client:externalClosed')
assert(api.ShowAccessDocument({action='show',card={}}))
assert(focus[1] and not focus[2])
handlers.onClientResourceStop('shift_accesscard')
assert(not focus[1] and not keep and sent.type=='forceClose')
assert(api.ShowAccessDocument({action='show',card={}}))
handlers.onClientResourceStop('shift_idcard')
assert(not focus[1] and not keep)
print('PASS: shared viewer focus, duplicate prevention, close and resource stop cleanup')
