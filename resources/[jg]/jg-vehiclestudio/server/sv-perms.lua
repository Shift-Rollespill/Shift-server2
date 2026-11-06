--[[
  Description:
    Handles server-side ACE permission checks.

  Global Namespace:
    Perms.Server

  Globals:
    Perms.Server.IsAllowed

  Exports:
    None
]]--

Perms = Perms or {}
Perms.Server = Perms.Server or {}

---@param source number
---@return boolean
function Perms.Server.IsAllowed(source)
  local playerId = tonumber(source) or 0
  local acePermission = Config.VehicleStudioAcePermission

  if playerId <= 0 then return true end
  if not acePermission then return true end
  if IsPlayerAceAllowed(playerId --[[@as string]], acePermission) then return true end

  return false
end
