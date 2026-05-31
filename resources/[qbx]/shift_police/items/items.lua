return {
    ["spikestrip"] = {
        label = "Spikermatte",
        weight = 500,
        client = {
            export = "shift_police.deploySpikestrip"
        }
    },
    ["cuffs"] = {
        label = "Håndjern",
        weight = 150,
        client = {
            export = "shift_police.cuff"
        }
    },
    ["zipties"] = {
        label = "Strips",
        weight = 10,
        stack = false,
        consume = 0,
        durability = true,
        client = {
            export = "shift_police.ziptie"
        }
    },
    ["tools"] = {
	label = "Verktøy",
        description = "Kan brukes til å tjuvkoble kjøretøy.",
	weight = 800,
	consume = 1,
        stack = true,
        close = true,
		client = {
            export = "ND_Core.hotwire",
            event = "ND_Police:unziptie"
		}
	},
    ["handcuffkey"] = {
        label = "Håndjernnøkkel",
        weight = 10,
        client = {
            export = "shift_police.uncuff"
        }
    },
    ["boltcutter"] = {
        label = "Boltekutter",
        weight = 1800,
        stack = true,
        description = "Kan brukes til å kutte metall, håndjern også?"
    },
    ["casing"] = {
        label = "Patronhylse"
    },
    ["projectile"] = {
        label = "Prosjektil"
    },
}
