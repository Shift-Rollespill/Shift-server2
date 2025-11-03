Inventory = {}
Inventory.custom = false

if GetResourceState('qb-inventory') ~= 'missing' then
    Inventory.qb = false
    Inventory.custom = false
end

if GetResourceState('qs-inventory') ~= 'missing' then
    Inventory.qs = false
    Inventory.custom = false
end

if GetResourceState('core_inventory') ~= 'missing' then
    Inventory.core = false
    Inventory.custom = false
end

if GetResourceState('ps-inventory') ~= 'missing' then
    Inventory.ps = false
    Inventory.custom = false
end

if GetResourceState('lj-inventory') ~= 'missing' then
    Inventory.lj = false
    Inventory.custom = false
end

if GetResourceState('codem-inventory') ~= 'missing' then
    Inventory.codem = false
    Inventory.custom = false
end

if GetResourceState('ox_inventory') ~= 'missing' then
    Inventory.ox = true
    Inventory.custom = false
end
