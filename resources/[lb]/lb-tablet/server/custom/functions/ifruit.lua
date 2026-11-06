-- iFruit (shift_telefon) i stedet for lb-phone: telefonnummer i ansatt- og tjenestelistene og sok pa nummer i MDT.
-- Brukes bare nar Config.LBPhone er av og shift_telefon kjorer. Nummeret er telefonen personen sist brukte.

---@return boolean
function IFruitActive()
    return not Config.LBPhone and GetResourceState("shift_telefon") == "started"
end

---@param alias string tabellnavnet i sporringen
---@param idExpr string uttrykket for citizenid, f.eks. "u.citizenid {COLLATE}"
---@return string
function IFruitPhoneJoin(alias, idExpr)
    return ([[LEFT JOIN (
        SELECT first_owner AS id, SUBSTRING_INDEX(GROUP_CONCAT(number ORDER BY last_used DESC), ',', 1) AS phone_number
        FROM telefon_phones WHERE first_owner IS NOT NULL GROUP BY first_owner
    ) %s ON %s = %s.id]]):format(alias, idExpr, alias)
end
