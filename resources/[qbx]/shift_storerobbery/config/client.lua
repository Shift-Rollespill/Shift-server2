return {

    ----------------------------------------------
    --    💃 Customize animations and props
    ----------------------------------------------

    anims = {
        lockpick = {
            dict = 'missheistfbisetup1',
            clip = 'hassle_intro_loop_f'
        },
        register = {
            label = 'Tømmer kasse..',
            description = 'Du begynner å tømme kassa for kontanter',
            icon = 'fas fa-sack-dollar',
            duration = 30000,
            position = 'bottom',
            useWhileDead = false,
            canCancel = true,
            disable = { car = true, move = true, combat = true },
            -- Vanlig GTA-animasjon for å ta penger fra kassa, uten bag
            anim = { dict = 'oddjobs@shop_robbery@rob_till', clip = 'loop' },
        },
        hackPC = {
            dict = 'anim@heists@prison_heiststation@cop_reactions',
            clip = 'cop_b_idle'
        },
        safe = {
            label = 'Tømmer safe..',
            description = 'Du begynner å tømme safen for kontanter',
            icon = 'fas fa-sack-dollar',
            duration = 90000,
            position = 'bottom',
            useWhileDead = false,
            canCancel = false,
            disable = { car = true, move = true, combat = true },
            -- Bøyer seg ned med overkroppen og tar pengene med armene (ingen bag).
            -- flag 1 = hele kroppen i loop.
            anim = { dict = 'amb@prop_human_bum_bin@idle_b', clip = 'idle_d', flag = 1 },
        }
    }

}
