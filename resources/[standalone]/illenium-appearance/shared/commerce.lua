-- Per-drawable prices. Texture changes and removing props are always free.
Config.ClothingPrices = Config.ClothingPrices or {
    components = {[1]=25,[3]=10,[4]=65,[5]=45,[6]=55,[7]=25,[8]=35,[9]=90,[10]=10,[11]=85},
    props = {[0]=25,[1]=30,[2]=15,[6]=45,[7]=20},
    variationStep = 5,
    items = {components={},props={}}
}
-- Keys are indexes in Config.Stores. Missing entries mean the full catalog.
-- Example: Config.StoreCatalogs[2] = {
--   allowed={components={[11]={0,1,2,5},[4]={0,1,3}},props={[0]={-1,0,1}}},
--   items={components={[11]={[5]=120}},props={}}
-- }
-- Only listed slots are restricted; add {} to a slot to disable its new items.
Config.StoreCatalogs = Config.StoreCatalogs or {}
AppearanceCommerce = {}
function AppearanceCommerce.allowed(rules,field,id,drawable)
    local list=rules and rules.allowed and rules.allowed[field] and rules.allowed[field][id]
    if not list or drawable==-1 then return true end
    for _,value in ipairs(list) do if value==drawable then return true end end
    return false
end
function AppearanceCommerce.price(rules,field,id,drawable)
    if drawable<0 then return 0 end
    local function override(items)
        return items and items[field] and items[field][id] and items[field][id][drawable]
    end
    local exact=override(rules and rules.items) or override(Config.ClothingPrices.items)
    if exact~=nil then return math.max(0,math.floor(exact)) end
    local base=Config.ClothingPrices[field][id] or 0
    return base==0 and 0 or base+(drawable%5)*(Config.ClothingPrices.variationStep or 0)
end
function AppearanceCommerce.total(baseline,appearance,rules)
    if not baseline or baseline.model~=appearance.model then return nil,'model' end
    local total=0
    for field,idKey in pairs({components='component_id',props='prop_id'}) do
        local old,seen={},{}
        for _,item in ipairs(baseline[field] or {}) do old[item[idKey]]=item.drawable end
        for _,item in ipairs(appearance[field] or {}) do
            local id=item[idKey]
            if seen[id] then return nil,'appearance' end
            seen[id]=true
            if item.drawable~=old[id] then
                if not AppearanceCommerce.allowed(rules,field,id,item.drawable) then return nil,'unavailable' end
                total=total+AppearanceCommerce.price(rules,field,id,item.drawable)
            end
        end
    end
    return total
end
-- Keep the stock clothing stores, barbers and tattoo studios; remove surgeons.
if Config.Stores then
    for i=#Config.Stores,1,-1 do if Config.Stores[i].type=='surgeon' then table.remove(Config.Stores,i) end end
    for _,store in ipairs(Config.Stores) do store.showBlip=true end
end
