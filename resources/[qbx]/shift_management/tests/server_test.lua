-- Run from repository root: lua resources/[qbx]/shift_management/tests/server_test.lua
local callbacks, events, players, stored, exported = {}, {}, {}, {}, {}
local assertions = 0
local function check(value, message) assertions=assertions+1 assert(value, message) end
local function eq(a,b,message) check(a==b, (message or '')..' expected '..tostring(b)..', got '..tostring(a)) end
local function player(src,cid,job,grade,boss)
    local p={PlayerData={source=src,citizenid=cid,job={name=job,isboss=boss,grade={level=grade},onduty=false},charinfo={firstname=cid,lastname='Test'},money={bank=1000}},Functions={}}
    p.Functions.RemoveMoney=function(_,amount) p.PlayerData.money.bank=p.PlayerData.money.bank-amount return true end
    p.Functions.AddMoney=function(_,amount) p.PlayerData.money.bank=p.PlayerData.money.bank+amount return true end
    p.Functions.Save=function() end
    players[src or cid]=p
    return p
end
local function byCid(cid) for _,p in pairs(players) do if p.PlayerData.citizenid==cid then return p end end end
local core={Functions={GetPlayer=function(src) return players[src] end, GetPlayerByCitizenId=byCid,GetOfflinePlayerByCitizenId=byCid,CreateCallback=function(name,fn) callbacks[name]=fn end,GetPlayers=function() local ids={} for src in pairs(players) do if type(src)=='number' then ids[#ids+1]=src end end return ids end}}
local grades={} for i=0,10 do grades[i]={name='Grade '..i} end
local jobChanges=0
local qbx={GetCoreObject=function() return core end,GetJob=function() return {grades=grades} end,GetPlayer=function(_,src)return players[src]end,GetPlayerByCitizenId=function(_,cid)return byCid(cid)end,GetOfflinePlayer=function(_,cid)return byCid(cid)end,SetJob=function(_,cid,job,grade) jobChanges=jobChanges+1 local p=byCid(cid) p.PlayerData.job.name=job p.PlayerData.job.grade.level=grade p.PlayerData.job.isboss=grade>=8 return true end,SetJobDuty=function()end,RemovePlayerFromJob=function(_,cid) byCid(cid).PlayerData.job.name='unemployed' return true end,SetPlayerPrimaryJob=function() return true end,GetJobs=function() return {} end,GetGroupMembers=function() return {} end}
local bankSuccess=false
exports=setmetatable({['qb-core']=qbx,qbx_core=qbx,ox_inventory={RegisterStash=function()end,registerHook=function()end},['Renewed-Banking']={getAccountMoney=function()return 100000 end,addAccountMoney=function()return bankSuccess end,removeAccountMoney=function()return bankSuccess end}}, {__call=function(_,name,fn) exported[name]=fn end})
promise={new=function() return {resolve=function(self,value)self.value=value self.resolved=true end} end}
Citizen={Await=function(p) assert(p.resolved,'unresolved promise') return p.value end}
CreateThread=function()end
RegisterCommand=function()end
RegisterNetEvent=function(name,fn) events[name]=fn end
AddEventHandler=RegisterNetEvent
RegisterServerEvent=RegisterNetEvent
TriggerClientEvent=function()end
TriggerEvent=function()end
GetCurrentResourceName=function()return 'shift_management'end
GetPlayerRoutingBucket=function()return 0 end
GetPlayerPed=function(src)return src or 0 end
local vecmt={__sub=function(a,b)return setmetatable({v=a.v-b.v},getmetatable(a))end,__len=function(a)return math.abs(a.v)end}
GetEntityCoords=function()return setmetatable({v=0},vecmt)end
json={encode=function(v)return v end,decode=function(v)if v=='broken' then error('json')end return v end}
Config={BossSections={'dashboard','employees','transactions','accesscard','settings','manage_access'},DutyTracking={enabled=true},Dashboard={chartDays=7},SocietyPayment='bank'}
MySQL={ready=function(fn)fn()end,query={await=function()return {}end},single={await=function(_,args)return stored[args[1]..':'..args[2]]end},update={await=function(sql,args)stored[args[1]..':'..args[2]]=not sql:find('DELETE') and {sections=args[3]} or nil return 1 end}}
local function callable(fn) return setmetatable({await=fn},{__call=function(_,...)return fn(...)end}) end
MySQL.insert=callable(function() return 0 end) -- ingen bedriftskonto: innskudd og uttak feiler
dofile('resources/[qbx]/shift_management/server/sv_permissions.lua')
dofile('resources/[qbx]/shift_management/server/sv_economy.lua')
dofile('resources/[qbx]/shift_management/server/sv_boss.lua')
local director=player(1,'director','police',10,true)
local delegate=player(2,'delegate','police',6,false)
local junior=player(3,'junior','police',2,false)
local peer=player(4,'peer','police',6,false)
local other=player(5,'other','ambulance',1,false)
local offline=player(nil,'offline','police',1,false)
local function call(name,src,...)
    local called,result=false,nil
    callbacks[name](src,function(value)called=true result=value end,...)
    check(called,'callback must answer '..name)
    return result
end
check(HasBossPermission(director,'manage_access'),'director can delegate')
check(not HasBossPermission(delegate),'nonboss has no implicit access')
local result=call('shift_management:server:setBossSections',1,'delegate',{'employees','manage_access','accesscard'})
check(result.ok,'director can grant access')
check(call('shift_management:server:canOpenBossMenu',2),'delegated nonboss can open')
check(not HasBossPermission(delegate,'transactions'),'sections enforced')
check(call('shift_management:server:setBossSections',2,'junior',{'employees'}).ok,'delegation down ranks')
check(not call('shift_management:server:setBossSections',2,'junior',{'transactions'}).ok,'cannot grant missing right')
for _,cid in ipairs({'delegate','peer','director','other'}) do
    check(not call('shift_management:server:setBossSections',2,cid,{}).ok,'deny target '..cid)
    check(not call('qb-bossmenu:server:GradeUpdate',2,{cid=cid,grade=1}).ok,'deny grade target '..cid)
    check(not call('qb-bossmenu:server:FireEmployee',2,cid).ok,'deny fire target '..cid)
end
for _,grade in ipairs({6,7,-1,1.5}) do check(not call('qb-bossmenu:server:GradeUpdate',2,{cid='junior',grade=grade}).ok,'deny grade '..grade)end
check(not call('qb-bossmenu:server:GradeUpdate',2,'bad').ok,'malformed request')
eq(jobChanges,0,'denials cannot mutate')
check(call('qb-bossmenu:server:GradeUpdate',2,{cid='offline',grade=3}).ok,'offline promotion uses core')
eq(offline.PlayerData.job.grade.level,3)
check(call('qb-bossmenu:server:FireEmployee',2,'offline').ok,'offline dismissal uses core')
check(not call('qb-bossmenu:server:HireEmployee',2,4,1).ok,'hire cannot demote peer')
check(not call('qb-bossmenu:server:HireEmployee',2,3,6).ok,'hire cannot grant own rank')
check(not call('shift_management:server:withdrawSociety',2,100).ok,'employee permission cannot withdraw')
local before=director.PlayerData.money.bank
check(not call('shift_management:server:withdrawSociety',1,100).ok,'bank false does not pay out')
eq(director.PlayerData.money.bank,before,'no money created')
check(not call('shift_management:server:depositSociety',1,100).ok,'bank false deposit fails')
eq(director.PlayerData.money.bank,before,'failed deposit refunded')
check(call('shift_management:server:setBossSections',1,'delegate',{}).ok,'revoke all')
check(not call('shift_management:server:canOpenBossMenu',2),'revoked player cannot open')
stored['delegate:police']={sections='broken'}
check(not HasBossPermission(delegate),'invalid stored permission fails closed')

-- Gradendringer: standardtilganger følger graden og lagres aldri; degradering fjerner delegeringer.
local chief=player(6,'chief','police',8,true)
check(HasBossPermission(chief,'transactions'),'boss grade has default access')
check(call('qb-bossmenu:server:GradeUpdate',1,{cid='chief',grade=2}).ok,'director demotes boss')
check(not HasBossPermission(chief,'transactions'),'demoted boss loses default access')
eq(stored['chief:police'],nil,'demotion stores nothing')
local rookie=player(7,'rookie','police',2,false)
check(call('qb-bossmenu:server:GradeUpdate',1,{cid='rookie',grade=8}).ok,'director promotes to boss grade')
check(HasBossPermission(rookie,'transactions'),'promoted boss gets default access')
local helper=player(8,'helper','police',2,false)
check(call('shift_management:server:setBossSections',1,'helper',{'accesscard'}).ok,'delegate to helper')
check(call('qb-bossmenu:server:GradeUpdate',1,{cid='helper',grade=3}).ok,'promote helper')
check(HasBossPermission(helper,'accesscard'),'promotion keeps delegation')
check(call('qb-bossmenu:server:GradeUpdate',1,{cid='helper',grade=1}).ok,'demote helper')
check(not HasBossPermission(helper,'accesscard'),'demotion clears delegation')
check(call('qb-bossmenu:server:FireEmployee',1,'helper').ok,'fire helper')
eq(stored['helper:police'],nil,'dismissal clears row')

-- En mellomleder skal ikke kunne fjerne faner hen ikke selv ser.
local mid=player(9,'mid','police',6,false)
local low=player(10,'low','police',2,false)
check(call('shift_management:server:setBossSections',1,'mid',{'employees','manage_access'}).ok,'grant mid')
check(call('shift_management:server:setBossSections',1,'low',{'employees','transactions'}).ok,'grant low')
check(call('shift_management:server:setBossSections',9,'low',{}).ok,'mid edits low')
check(HasBossPermission(low,'transactions'),'hidden section kept')
check(not HasBossPermission(low,'employees'),'visible section removed')

-- Duty: repeated duty events, midnight, job switch, reconnect, and cross-job isolation.
local actualTime,actualDate=os.time,os.date
local clock=actualTime({year=2026,month=9,day=9,hour=23,min=59,sec=0})
os.time=function(t)return t and actualTime(t) or clock end
os.date=function(format,t)return actualDate(format,t or clock)end
local logs={}
MySQL.transaction={await=function(batch)
    for _,entry in ipairs(batch) do
        local a=entry.values
        local key=table.concat({a[1],a[2],a[3]},':')
        logs[key]=(logs[key] or 0)+a[4]
    end
    return true
end}
MySQL.query.await=function(sql,args)
    if sql:find('CREATE TABLE')then return {} end
    local rows={}
    for key,seconds in pairs(logs) do
        local cid,job,date=key:match('([^:]+):([^:]+):(.+)')
        if cid==args[1] and job==args[2]then rows[#rows+1]={date=date,seconds=seconds}end
    end
    table.sort(rows, function(a,b) return a.date < b.date end)
    return rows
end
local employment = {}
local permissionSingle, permissionUpdate = MySQL.single.await, MySQL.update.await
MySQL.single.await = function(sql, args)
    if sql:find('shift_management_employment') then return employment[args[1]..':'..args[2]] end
    return permissionSingle(sql, args)
end
MySQL.update.await = function(sql, args)
    if sql:find('shift_management_employment') then
        local key=args[1]..':'..args[2]
        if not employment[key] or not sql:find('INSERT IGNORE') then employment[key]={date=args[3],start_source=args[4] or 'hired'} end
        return 1
    end
    return permissionUpdate(sql,args)
end
junior.PlayerData.job.onduty=true
dofile('resources/[qbx]/shift_management/server/sv_duty.lua')
clock=clock+30 events['QBCore:Server:SetDuty'](3,true)
clock=clock+90
local stats=call('shift_management:server:getDutyStats',1,'junior')
eq(stats.totalAllTime,120,'duplicate duty event must not reset start')
eq(stats.today,60,'midnight splits dates')
eq(stats.employmentStart,'2026-09-09','existing employee starts at first logged day')
eq(stats.currentDate,'2026-09-10','calendar uses server date')
eq(#stats.daily,2,'two calendar dates')
eq(stats.thisWeek,120,'calendar week total')
eq(stats.weeks[1].seconds,120,'week history')
clock=clock+30 junior.PlayerData.job.onduty=false events['QBCore:Server:SetDuty'](3,false)
stats=call('shift_management:server:getDutyStats',1,'junior')
eq(stats.totalAllTime,150,'duty stop flush')
clock=clock+600
stats=call('shift_management:server:getDutyStats',1,'junior')
eq(stats.totalAllTime,150,'off duty never counts')
junior.PlayerData.job.onduty=true events['QBCore:Server:SetDuty'](3,true)
clock=clock+60 junior.PlayerData.job.name='ambulance' events['QBCore:Server:OnJobUpdate'](3,junior.PlayerData.job)
clock=clock+30 junior.PlayerData.job.name='police' events['QBCore:Server:OnJobUpdate'](3,junior.PlayerData.job)
stats=call('shift_management:server:getDutyStats',1,'junior')
eq(stats.totalAllTime,210,'exclude time from another job')
eq(call('shift_management:server:getDutyStats',1,'other'),nil,'cross-job stats denied')
clock=clock+20 events['QBCore:Server:OnPlayerUnload'](3)
clock=clock+100
stats=call('shift_management:server:getDutyStats',1,'junior')
eq(stats.totalAllTime,230,'character logout ends time')
RecordDutyEmploymentStart('junior','police')
stats=call('shift_management:server:getDutyStats',1,'junior')
eq(stats.employmentStart,'2026-09-10','rehire starts new calendar')
eq(stats.employmentStartSource,'hired','real hire date is recorded')
print(('PASS: %d assertions (permissions, ranks, grade changes, money failures, duty lifecycle)'):format(assertions))

