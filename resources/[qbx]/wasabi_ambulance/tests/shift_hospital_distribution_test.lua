-- Kjør fra wasabi_ambulance: lua tests/shift_hospital_distribution_test.lua
local sourceFile = assert(io.open('../shift_nav/server.lua')):read('*a')
local first = assert(sourceFile:find('local hospitalReceiptLocks = {}', 1, true))
local last = assert(sourceFile:find("exports('SendPaycheckLog'", first, true))
local snippet = sourceFile:sub(first, last - 1)
local distribute, transaction, fail, accountFailure
local receipt = { id = 1, paid = 1200, distributed = 0 }
exports = function(name, fn) if name == 'DistributeHospitalReceipt' then distribute = fn end end
Config = { Tax = { distribution = { enabled = true, accounts = {
    { job = 'police', label = 'Politiet', percent = 40 },
    { job = 'ambulance', label = 'Ambulansen', percent = 40 },
    { job = 'unemployed', label = 'NAV', percent = 20 }
} } } }
function createSocietyAccount(job)
    if accountFailure then return nil end
    return { iban = 'tax_' .. job }
end
function TriggerClientEvent() end
MySQL = {
    single = { await = function() return receipt end },
    transaction = { await = function(queries)
        transaction = queries
        if fail then return false end
        receipt.distributed = receipt.paid
        return true
    end }
}
assert(load(snippet, 'hospital-distribution'))()
assert(distribute(1))
assert(#transaction == 8, 'Fordeling og kvittering må ligge i samme transaksjon')
assert(transaction[2].values[1] == 480 and transaction[4].values[1] == 480 and transaction[6].values[1] == 240)
assert(transaction[1].query:find('distributed = 0', 1, true), 'Kvitteringen må låses før utbetaling')
assert(transaction[2].query:find('distributed = -paid', 1, true), 'Utbetaling krever reservert kvittering')
assert(not distribute(1), 'Betalt kvittering må ikke utbetales igjen')
receipt.distributed = 0
fail = true
assert(not distribute(1) and receipt.distributed == 0, 'Feil skal tillate et senere forsøk')
fail = false
accountFailure = true
assert(not distribute(1), 'Ingen delvis utbetaling ved manglende konto')
accountFailure = false
Config.Tax.distribution.accounts[1].percent = 30
assert(not distribute(1), 'Fordeling må summere til 100 prosent')
print('OK: atomisk NAV-fordeling, beløp, gjentakelser, feil og prosentkontroll')
