-- Native audio calls are recorded, never executed against a running game.
local checks=0
local function check(value,label) assert(value,label);checks=checks+1 end
local events, exportFns, emitted = {}, {}, {}
function RegisterNetEvent(name,fn) events[name]=fn end
function AddEventHandler(name,fn) events[name]=fn end
function GetInvokingResource() return 'shift_radio' end
function GetPlayers() return {'1','2','3'} end
function GetPlayerName(id) return 'player'..id end
function TriggerClientEvent(name,id,data) emitted[name..':'..id]=data end
exports=function(name,fn) exportFns[name]=fn end
voiceData={[1]={radio=12.5},[2]={radio=0},[3]={radio=3}}
radioData={[12.5]={[1]=false}}
dofile('resources/[voice]/pma-voice/server/module/radio_speakers.lua')
local emitter={radioId='r',channel=12.5,x=0,y=0,z=0,volume=.5,range=8,private=false}
exportFns.setRadioSpeakerRoutes({[1]={[2]=emitter}})
check(emitted['pma-voice:radioSpeakerTargets:1'][2],'Sender gets nearby receive-only target')
check(next(emitted['pma-voice:radioSpeakerAudio:2'])==nil,'No open microphone relay while not using PTT')
radioData[12.5][1]=true;refreshRadioSpeakerRoutes()
check(emitted['pma-voice:radioSpeakerAudio:2'][1].radioId=='r','PTT opens authorized speaker path')
check(next(emitted['pma-voice:radioSpeakerAudio:3'])==nil,'Unrelated player receives no stream')
radioData[12.5][1]=false;refreshRadioSpeakerRoutes()
check(next(emitted['pma-voice:radioSpeakerAudio:2'])==nil,'Releasing PTT removes playback')
radioData[12.5][1]=true;voiceData[1].radio=3;refreshRadioSpeakerRoutes()
check(next(emitted['pma-voice:radioSpeakerTargets:1'])==nil,'Old channel route is invalid after retuning')
voiceData[1].radio=12.5;events.onResourceStop('shift_radio')
check(next(emitted['pma-voice:radioSpeakerTargets:1'])==nil,'Stopping radio resource clears send targets')

local volumes, mixes, direct, targetCalls={}, {}, {}, {}
local mixCalls = 0
local position={x=0,y=0,z=0}
radioData={};callData={};radioPressed=false;voiceTarget=1
local mutedPlayers={}
exports={['pma-voice']={isPlayerMuted=function(_,id) return mutedPlayers[id] end}}
function CreateThread() end
function PlayerPedId() return 2 end
function GetEntityCoords() return position end
function GetPlayerFromServerId() return -1 end
function GetGameplayCamRot() return {z=0} end
function GetConvarInt(_,fallback) return fallback end
function CreateAudioSubmix() return 5 end
function SetAudioSubmixEffectRadioFx() end
function SetAudioSubmixEffectParamInt() end
function GetHashKey() return 0 end
function AddAudioSubmixOutput() end
function SetAudioSubmixOutputVolumes() end
function MumbleSetVolumeOverrideByServerId(id,v) volumes[id]=v end
function MumbleSetSubmixForServerId(id,v) mixes[id]=v; mixCalls=mixCalls+1 end
function restoreDefaultSubmix(id) mixes[id]=-1 end
function isRadioEnabled() return true end
function toggleVoice(id,enabled,kind) direct[id]=kind end
function MumbleClearVoiceTargetPlayers() targetCalls.clear=true end
function addVoiceTargets(...) targetCalls.tables={...} end
function GetCurrentResourceName() return 'pma-voice' end
dofile('resources/[voice]/pma-voice/client/module/radio_speakers.lua')
local receive=events['pma-voice:radioSpeakerAudio']
receive({['1']=emitter})
check(volumes[1]==.75,'Ground speaker boosts item volume without exceeding maximum')
check(mixes[1]==5,'Speaker receives radio effect submix')
local previousMixCalls=mixCalls
refreshRadioSpeakerVoice(1);refreshRadioSpeakerVoice(1)
check(mixCalls==previousMixCalls,'Stable playback never reapplies the same submix')
position={x=4,y=0,z=0};refreshRadioSpeakerVoice(1)
check(math.abs(volumes[1]-.375)<.0001,'Gentler attenuation preserves audibility halfway through range')
position={x=9,y=0,z=0};refreshRadioSpeakerVoice(1)
check(volumes[1]==-1 and mixes[1]==-1,'Leaving audible range restores normal voice')
position={x=0,y=0,z=0};receive({[1]=emitter});receive({})
check(volumes[1]==-1,'Removed speaker stops voice override')
receive({[1]=emitter});radioData[1]=true;refreshRadioSpeakerVoice(1)
check(direct[1]=='radio','Existing direct radio reception takes priority')
radioData={};receive({[1]=emitter});callData[1]=true;refreshRadioSpeakerVoice(1)
check(direct[1]=='call','Phone calls keep their own audio route')
callData={};receive({[1]=emitter});mutedPlayers[1]=true;refreshRadioSpeakerVoice(1)
check(volumes[1]==0,'Speaker cleanup must not unmute a muted player')
mutedPlayers={};events['pma-voice:radioSpeakerTargets']({['3']=true})
check(radioSpeakerTargets[3] and #targetCalls.tables==1,'Idle player never transmits to speaker listeners')
radioPressed=true;events['pma-voice:radioSpeakerTargets']({['3']=true})
check(#targetCalls.tables==3 and targetCalls.tables[3][3],'PTT includes speaker listeners in transmit targets')
print(('PASS: %d PTT, relay, volume and voice-priority checks'):format(checks))
