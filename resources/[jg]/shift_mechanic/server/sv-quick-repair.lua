-- Server-side for client/cl-quick-repair.lua -- forbruker repair_kit kun når feltreparasjonen
-- faktisk fullføres (ikke ved avbrutt progressbar).

RegisterNetEvent("shift_mechanic:server:finishQuickEngineRepair", function()
  local src = source
  if not Framework.Server.HasItem(src, "repair_kit") then return end

  Framework.Server.RemoveItem(src, "repair_kit", 1)
end)
