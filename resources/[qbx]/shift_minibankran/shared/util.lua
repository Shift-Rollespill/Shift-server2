--- Stabil nøkkel for en kart-plassert minibank.
--- Koordinatene er identiske hos alle klienter og på serveren, så nøkkelen
--- blir den samme overalt - og den kan ikke forfalskes uten at serveren
--- oppdager at den ikke stemmer med koordinatene som sendes med.
--- @param coords vector3
--- @return string
function AtmKey(coords)
    return ('%.1f:%.1f:%.1f'):format(coords.x, coords.y, coords.z)
end
