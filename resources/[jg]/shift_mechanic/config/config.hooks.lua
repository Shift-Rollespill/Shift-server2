--[[
  Description:
    Server-only extension hooks for JG Mechanic events.

  Global Namespace:
    None

  Globals:
    None

  Exports:
    None
]]--

---@param orderId integer
---@param mechanicId string
---@param plate string
---@param cart table
---@param cartTotal number
---@param cartProps table
---@param paymentMethod string
RegisterNetEvent("jg-mechanic:server:order-placed-config", function(orderId, mechanicId, plate, cart, cartTotal, cartProps, paymentMethod)
  if (tonumber(source) or 0) > 0 then return end

  local mechanic = Config.MechanicLocations[mechanicId]
end)

---@class InvoicePaymentHookContext
---@field invoice table Database invoice record.
---@field payer { source: integer, identifier: string, name?: string }
---@field mechanic { id: string, job?: string, label?: string, type?: string }
---@field amount number
---@field paymentMethod "bank" | "cash"
---@field senderPlayerId? integer Mechanic who issued the invoice, when available.
---@field result? { success: boolean, commissionAmount: number, societyContribution: number }

---Runs after payment validation and immediately before the payer is charged.
---This is a notification hook and cannot cancel the payment.
---@param context InvoicePaymentHookContext
RegisterNetEvent("jg-mechanic:server:before-invoice-paid", function(context)
  if (tonumber(source) or 0) > 0 then return end
end)

---Runs only after the payment, commission, society contribution, and paid status update succeed.
---@param context InvoicePaymentHookContext
RegisterNetEvent("jg-mechanic:server:after-invoice-paid", function(context)
  if (tonumber(source) or 0) > 0 then return end
end)
