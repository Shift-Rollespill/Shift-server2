function AddTextEntry(key, value)
    Citizen.InvokeNative(GetHashKey("ADD_TEXT_ENTRY"), key, value)
end

Citizen.CreateThread(function()

    -- Endringer på motorveinavn
    AddTextEntry('LA_PUERTA_FWY', 'Ring 3')  -- La Puerta Freeway -> Ring 3
    AddTextEntry('OLYMPIC_FWY', 'Ring 2')    -- Olympic Freeway -> Ring 2
    AddTextEntry('GREAT_OCEAN_HWY', 'E-18')   -- Great Ocean Highway -> E-18
    AddTextEntry('LS_FREEWAY', 'E-6')         -- Los Santos Freeway -> E-6

    -- De andre plassene (samme som tidligere)
    AddTextEntry('DOWNT', 'Oslo Sentrum')
    AddTextEntry('PBOX', 'Grønland')
    AddTextEntry('MIRR', 'Grünerløkka')
    AddTextEntry('STRAW', 'Gamle Oslo')
    AddTextEntry('ELYSIAN', 'Ekeberg')
    AddTextEntry('TERMINA', 'Oslo Havn')
    AddTextEntry('AIRP', 'Oslo Lufthavn')

    -- Vest-Oslo og nærliggende områder
    AddTextEntry('RICHM', 'Bislett')
    AddTextEntry('BURTON', 'Majorstua')
    AddTextEntry('ROCKF', 'Skøyen')
    AddTextEntry('VCANA', 'Frogner')

    -- Ytre Oslo og Marka
    AddTextEntry('CHIL', 'Holmenkollen')
    AddTextEntry('CMSW', 'Sognsvann')
    AddTextEntry('MTCHIL', 'Nordmarka')

    -- Øst og omegn (har fjernet Tøyen, Østensjø, Lillestrøm, Lørenskog)
    AddTextEntry('DAVIS', ' ')  -- Ingen spesifikk plass
    AddTextEntry('RANCHO', ' ') -- Ingen spesifikk plass
    AddTextEntry('DESRT', ' ')  -- Ingen spesifikk plass
    AddTextEntry('GRAPES', ' ') -- Ingen spesifikk plass

    -- Sør og havneområder (fjernet de uønskede)
    AddTextEntry('STAD', ' ')  -- Ingen spesifikk plass
    AddTextEntry('BEACH', ' ') -- Ingen spesifikk plass
    AddTextEntry('PALCOV', ' ') -- Ingen spesifikk plass
    AddTextEntry('DELSOL', ' ') -- Ingen spesifikk plass
    AddTextEntry('OCEANA', ' ') -- Ingen spesifikk plass

    -- Nyere områder utenfor Oslo
    AddTextEntry('SANDY', 'Hønefoss')
    AddTextEntry('GRAPES2', 'Gol')
    AddTextEntry('GRAPES3', 'Jevnaker')
    AddTextEntry('GRAPES4', 'Tyrifjorden')
    AddTextEntry('GRAPES5', 'Ila Fengsel')

    -- Vestkysten og Bærum
    AddTextEntry('DELPE', 'Lysaker')
    AddTextEntry('RICHM2', 'Stabæk')

    -- Nord og militærområder
    AddTextEntry('ARMYB', 'Rena Leir')

end)
