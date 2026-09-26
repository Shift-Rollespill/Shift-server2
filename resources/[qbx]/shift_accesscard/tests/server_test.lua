-- Behavioral regression tests with in-memory database/inventory adapters.
local checks=0
local function check(v,msg) checks=checks+1 assert(v,msg)end
local function eq(a,b,msg)check(a==b,(msg or '')..': '..tostring(a)..' ~= '..tostring(b))end
local players={}
local function player(id,cid,job,grade)
    local p={PlayerData={source=id,citizenid=cid,job={name=job,grade={level=grade,name='Betjent'}},charinfo={firstname=cid,lastname='Test'}}}
    players[id]=p return p
end
local chief=player(1,'chief','police',10)
local employee=player(2,'employee','police',2)
local peer=player(3,'peer','police',10)
local foreign=player(4,'foreign','ambulance',1)
local function byCid(cid)for _,p in pairs(players)do if p.PlayerData.citizenid==cid then return p end end end
local qbx={GetPlayer=function(_,src)return players[src]end,GetPlayerByCitizenId=function(_,cid)return byCid(cid)end,GetOfflinePlayer=function(_,cid)return byCid(cid)end}
local rows={}
local lastId=1
local inventorySuccess=true
exports=setmetatable({qbx_core=qbx,shift_management={HasBossPermission=function(_,src)return src==1 or src==3 end},ox_inventory={AddItem=function()return inventorySuccess end,Search=function(_,_,_,items)
    if type(items)=='string' then return {{metadata={serial='new'}}} end
    local result={}
    for _,name in ipairs(items) do result[name]={{metadata={serial='new'}}} end
    return result
end}}, {__call=function()end})
GetResourceState=function()return 'started'end
IsPlayerAceAllowed=function(src)return src==99 end
GetGameTimer=function()return 100000 end
AddEventHandler=function()end
RegisterCommand=function()end
CreateThread=function()end
local callbacks={}
lib={callback={register=function(name,fn)callbacks[name]=fn end}}
json={encode=function(v)return v end,decode=function(v)return v end}
LogEvent=function()end
GetPlayerLatestPhoto=function()return 'https://example.invalid/portrait.png'end
local stamp=os.time()
Config={CardExpiry={enabled=true,durationDays=45},CardIssuers={police={minGrade=0}},CardManagers={police={minGrade=8}},Departments={police={item='politi_adgangskort',units={{key='patrulje'},{key='ledelse'}}},ambulance={item='helse_adgangskort',units={}}},AccessLevels={{level=1},{level=2}},KnownPermissions={'armory'},SerialPrefix={police='POL'},NewCardInvalidatesOldCards=true,MasterUnits={},StrictCardOwner=true,Doors={}}
MySQL={single={await=function(_,a)return rows[a[1]] end},query={await=function(sql,a)
    local result={}
    if sql:find('SELECT serial_number FROM')then
        check(sql:find('serial_number <> ?',1,true),'replacement query must exclude new card')
        for serial,row in pairs(rows)do
            if row.owner_citizenid==a[1] and row.department==a[2] and row.status=='active' and serial~=a[3]then result[#result+1]={serial_number=serial}end
        end
    end
    return result
end},insert={await=function(_,a)
    lastId=lastId+1
    rows.temp={id=lastId,serial_number='temp',owner_citizenid=a[1],department=a[2],unit=a[4],photo_snapshot_url=a[5],first_name=a[6],last_name=a[7],rank_label=a[8],status='active'}
    return lastId
end},update={await=function(sql,a)
    if sql:find('SET serial_number =',1,true)then rows[a[1]]=rows.temp rows.temp=nil rows[a[1]].serial_number=a[1]
    elseif sql:find("status = 'inactive'",1,true)then rows[a[3]].status='inactive'
    elseif sql:find("status = 'expired'",1,true)then rows[a[1]].status='expired'
    elseif sql:find('DELETE FROM',1,true)then for key,row in pairs(rows)do if row.id==a[1]then rows[key]=nil end end
    end
    return 1
end}}
dofile('resources/[qbx]/shift_accesscard/server/cards.lua')
dofile('resources/[qbx]/shift_accesscard/server/doorhook.lua')
check(CanAdminDoors(99),'admin recognized')
check(not CanAdminDoors(1),'chief is not server admin')
check(CanManageCardOwner(chief,{owner_citizenid='employee',department='police'}),'chief can manage junior')
check(not CanManageCardOwner(chief,{owner_citizenid='chief',department='police'}),'cannot change own permissions')
check(not CanManageCardOwner(chief,{owner_citizenid='peer',department='police'}),'cannot change equal rank')
check(not CanManageCardOwner(chief,{owner_citizenid='foreign',department='ambulance'}),'cannot change other department')
for _,name in ipairs({'findNearestDoor','listAllDoors','setDoorRequirement','removeDoorRequirement'})do
    local result=callbacks['shift_accesscard:'..name](1,1,'police')
    check(result.ok==false or next(result)==nil,'chief denied door operation '..name)
end
rows.old={serial_number='old',owner_citizenid='employee',department='police',status='active'}
local result=IssueCard(1,'employee')
check(result.ok,'issue succeeds')
check(rows[result.card.serial_number].status=='active','new replacement must remain active')
eq(rows.old.status,'inactive','old replacement invalidated')
local preserved=result.card.serial_number
inventorySuccess=false
-- A different issuer avoids the expected print cooldown.
result=IssueCard(3,'employee')
check(not result.ok,'full inventory rejects issuance')
eq(rows[preserved].status,'active','failed replacement preserves prior card')
rows.expiring={serial_number='expiring',status='active',expires_at=os.date('%Y-%m-%d %H:%M:%S',stamp+60)}
eq(GetCardBySerial('expiring').status,'active','initial card cached')
local realTime=os.time
os.time=function(t)return t and realTime(t) or stamp+120 end
local realDate=os.date
os.date=function(fmt,t)return realDate(fmt,t or stamp+120)end
eq(GetCardBySerial('expiring').status,'expired','cached card expires without resource restart')
rows.new={serial_number='new',owner_citizenid='employee',department='police',unit='patrulje',permissions={},status='active'}
check(FindUsableCardForDoor(2,'employee',{{department='police',min_unit='patrulje'}})~=nil,'valid door accepts')
check(FindUsableCardForDoor(2,'employee',{{department='police',min_unit='missing'}})==nil,'unknown unit fails closed')
check(FindUsableCardForDoor(2,'employee',{{department='police',min_unit='ledelse'}})==nil,'unit hierarchy enforced')
check(FindUsableCardForDoor(2,'employee',{{department='police',required_permission='armory'}})==nil,'special permission enforced')
check(FindUsableCardForDoor(2,'other',{{department='police'}})==nil,'strict owner enforced')
check(not SetCardPermissions(1,'new',{'unknown'}).ok,'reject unconfigured permissions')
check(not SetCardAccessLevel(1,'new',-1).ok,'reject invalid access level')
print(('PASS: %d assertions (card replacement, expiry, department/rank and door security)'):format(checks))
