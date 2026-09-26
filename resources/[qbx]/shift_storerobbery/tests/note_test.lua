local functions,callbacks={},{}
local shown,focus
exports=setmetatable({ox_inventory={useItem=function(_,data,cb)
    assert(data.name=='store_safe_note'); cb({metadata={code='0042'}})
end}},{__call=function(_,name,fn) functions[name]=fn end})
function SetNuiFocus(value) focus=value end
function SendNUIMessage(data) shown=data end
function RegisterNUICallback(name,fn) callbacks[name]=fn end
function AddEventHandler() end
dofile('client/note.lua')
functions.readSafeNote({name='store_safe_note'})
assert(focus and shown.type=='safeNote' and shown.code=='0042','Post-it lost leading zeroes or did not open')
callbacks.closeNote({},function() end)
assert(not focus,'Closing note did not release focus')
print('PASS: inventory note use, four-digit display and focus cleanup')
