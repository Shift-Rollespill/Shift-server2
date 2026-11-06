--[[
    JOBBUNIFORMER  (E ved en jobbgarderobe)

    Hver jobb har én eller flere GRUPPER. En gruppe vises for alle med grad
    minGrade eller høyere ("PHS og oppover"). I spillet står uniformene i en
    liste med gruppenavnet som overskrift.

        police = {                                  -- jobbnavnet (som i qbx_core)
            {
                label = "PHS",                      -- overskrift i lista (kan utelates:
                                                    -- da brukes navnet på graden fra qbx_core)
                minGrade = 0,                       -- vises for grad 0 og oppover
                -- maxGrade = 1,                    -- valgfritt: skjules over denne graden
                uniforms = {
                    {
                        name = "Patrulje",
                        male   = { torso2 = {55, 0}, pants = {24, 0}, shoes = {51, 0} },
                        female = { torso2 = {48, 0}, pants = {133, 0}, shoes = {52, 0} },
                    },
                },
            },
        },

    Klær skrives som  del = {modell, farge}.  Delene som finnes:
        torso2    = jakke / overdel         t-shirt   = skjorte / t-skjorte under
        arms      = armer / hansker         pants     = bukse
        shoes     = sko                     vest      = skuddsikker vest
        accessory = nakke / slips / kjede   decals    = merker / jakkemerker
        bag       = bag / fallskjerm        mask      = maske
        hat       = hatt / caps             glass     = briller
        ear       = øreting                 watch     = klokke
        bracelet  = armbånd
    hat/glass/ear/watch/bracelet = {-1, 0} tar tingen av.
    Deler som ikke står i uniformen beholdes fra klærne spilleren har på.
    Mangler male eller female, vises uniformen bare for det andre kjønnet.

    Finnes ikke jobben her, brukes Config.Outfits i config.lua som før.
]]

Config.JobUniforms = {
    police = {
        -- Én gruppe per grad (grad 0 = PHS-student 1 ... grad 16 = Politidirektør).
        -- minGrade = 0 og ingen maxGrade: alle grader ser alle uniformene.
        -- Endre decals = {modell, farge} (merket) for gradene der det er feil.
        {
            label = "PHS-student 1",
            minGrade = 0,
            uniforms = {
                {
                    name = "PHS-student 1 (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 0}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 1 (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 0}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 1 (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 0}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 1 (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 0}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 1 (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 0}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "PHS-student 2",
            minGrade = 0,
            uniforms = {
                {
                    name = "PHS-student 2 (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 1}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 2 (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 1}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 2 (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 1}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 2 (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 1}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 2 (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 1}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "PHS-student 3",
            minGrade = 0,
            uniforms = {
                {
                    name = "PHS-student 3 (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 2}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 3 (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 2}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 3 (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 2}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 3 (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 2}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "PHS-student 3 (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 2}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politibetjent 1",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politibetjent 1 (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 3}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 1 (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 3}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 1 (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 3}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 1 (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 3}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 1 (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 3}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politibetjent 2",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politibetjent 2 (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 4}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 2 (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 4}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 2 (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 4}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 2 (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 4}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 2 (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 4}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politibetjent 3",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politibetjent 3 (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 5}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 3 (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 5}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 3 (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 5}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 3 (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 5}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politibetjent 3 (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 5}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politiførstebetjent",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politiførstebetjent (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 6}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiførstebetjent (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 6}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiførstebetjent (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 6}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiførstebetjent (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 6}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiførstebetjent (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 6}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politioverbetjent",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politioverbetjent (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 7}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politioverbetjent (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 7}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politioverbetjent (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 7}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politioverbetjent (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 7}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politioverbetjent (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 7}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politistasjonssjef",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politistasjonssjef (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 8}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politistasjonssjef (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 8}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politistasjonssjef (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 8}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politistasjonssjef (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 8}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politistasjonssjef (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 8}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politifullmektig",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politifullmektig (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 9}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politifullmektig (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 9}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politifullmektig (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 9}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politifullmektig (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 9}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politifullmektig (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 9}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politiadvokat",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politiadvokat (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 10}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiadvokat (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 10}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiadvokat (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 10}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiadvokat (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 10}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiadvokat (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 10}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politiinspektør",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politiinspektør (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 11}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiinspektør (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 11}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiinspektør (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 11}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiinspektør (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 11}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politiinspektør (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 11}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Driftsenhetsleder",
            minGrade = 0,
            uniforms = {
                {
                    name = "Driftsenhetsleder (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 12}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Driftsenhetsleder (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 12}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Driftsenhetsleder (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 12}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Driftsenhetsleder (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 12}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Driftsenhetsleder (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 12}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Visepolitimester",
            minGrade = 0,
            uniforms = {
                {
                    name = "Visepolitimester (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 13}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Visepolitimester (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 13}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Visepolitimester (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 13}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Visepolitimester (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 13}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Visepolitimester (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 13}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politimester",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politimester (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 14}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politimester (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 14}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politimester (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 14}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politimester (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 14}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politimester (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 14}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Ass. politidirektør",
            minGrade = 0,
            uniforms = {
                {
                    name = "Ass. politidirektør (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 15}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Ass. politidirektør (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 15}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Ass. politidirektør (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 15}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Ass. politidirektør (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 15}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Ass. politidirektør (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 15}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Politidirektør",
            minGrade = 0,
            uniforms = {
                {
                    name = "Politidirektør (sort, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {571, 16}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {48, 0}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politidirektør (sort, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {572, 16}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politidirektør (blå, kort)",
                    male   = { pants = {214, 0}, arms = {11, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {573, 16}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politidirektør (blå, lang u/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {574, 16}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Politidirektør (blå, lang m/slips)",
                    male   = { pants = {214, 0}, arms = {12, 0}, ["t-shirt"] = {221, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {575, 16}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
    },

    ambulance = {
        {
            label = "Student",
            minGrade = 0,
            uniforms = {
                {
                    name = "Student (rød, kort)",
                    male   = { pants = {211, 0}, arms = {11, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {562, 0}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Student (rød, lang)",
                    male   = { pants = {211, 0}, arms = {12, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {561, 0}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Ambulansearbeider",
            minGrade = 0,
            uniforms = {
                {
                    name = "Ambulansearbeider (rød, kort)",
                    male   = { pants = {211, 0}, arms = {11, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {562, 1}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Ambulansearbeider (rød, lang)",
                    male   = { pants = {211, 0}, arms = {12, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {561, 1}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Ambulansearbeider 2",
            minGrade = 0,
            uniforms = {
                {
                    name = "Ambulansearbeider 2 (rød, kort)",
                    male   = { pants = {211, 0}, arms = {11, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {562, 2}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Ambulansearbeider 2 (rød, lang)",
                    male   = { pants = {211, 0}, arms = {12, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {561, 2}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Paramedic",
            minGrade = 0,
            uniforms = {
                {
                    name = "Paramedic (rød, kort)",
                    male   = { pants = {211, 0}, arms = {11, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {562, 3}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Paramedic (rød, lang)",
                    male   = { pants = {211, 0}, arms = {12, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {561, 3}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Lege",
            minGrade = 0,
            uniforms = {
                {
                    name = "Lege (rød, kort)",
                    male   = { pants = {211, 0}, arms = {11, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {562, 4}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Lege (rød, lang)",
                    male   = { pants = {211, 0}, arms = {12, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {561, 4}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Anestesilege",
            minGrade = 0,
            uniforms = {
                {
                    name = "Anestesilege (rød, kort)",
                    male   = { pants = {211, 0}, arms = {11, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {562, 5}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Anestesilege (rød, lang)",
                    male   = { pants = {211, 0}, arms = {12, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {561, 5}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
        {
            label = "Operativ leder",
            minGrade = 0,
            uniforms = {
                {
                    name = "Operativ leder (rød, kort)",
                    male   = { pants = {211, 0}, arms = {11, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {562, 6}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
                {
                    name = "Operativ leder (rød, lang)",
                    male   = { pants = {211, 0}, arms = {12, 0}, ["t-shirt"] = {15, 0}, vest = {0, 0}, decals = {210, 0}, torso2 = {561, 6}, shoes = {25, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {-1, 0}, glass = {0, 0}, mask = {0, 0} },
                    female = { pants = {133, 0}, arms = {31, 0}, ["t-shirt"] = {35, 0}, vest = {34, 0}, torso2 = {327, 3}, shoes = {52, 0}, accessory = {0, 0}, bag = {0, 0}, hat = {0, 0}, glass = {0, 0}, mask = {0, 0} },
                },
            },
        },
    },
}
