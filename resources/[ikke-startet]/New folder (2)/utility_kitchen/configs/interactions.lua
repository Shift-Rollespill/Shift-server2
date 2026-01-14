Config.Interactions = {
    fryer = {
        oil = {
            label = "Hell olje i frityren",
            icon = "fas fa-droplet",
            distance = 2.0,
            items = {"sunflower_oil"}
        },
        throw_oil = {
            label = "Kast oljen",
            icon = "fas fa-droplet",
            distance = 2.0,
        },
        cooking = {
            label = "Plasser vare",
            icon = "fas fa-fire-burner",
            distance = 2.0,
        },
        store = {
            label = "Sett bort frityren",
            icon = "fas fa-box-archive",
            distance = 2.0,
        },
    },
    
    fryer_basket = {
        content = {
            label = "Hell frosne pommes frites",
            icon = "fas fa-snowflake",
            distance = 2.0,
            items = {"frozen_fries"}
        }
    },
    
    table_fries = {
        box = {
            label = "Legg i pommes frites",
            icon = "fas fa-box",
            distance = 2.0,  
        },
        refill = {
            label = "Plukk pommes frites",
            icon = "fas fa-hand",
            distance = 2.0,
        },
        paper = {
            label = "Legg pommes frites på bordet",
            icon = "fas fa-arrow-down",
            distance = 2.0,
        },
        paper_clear = {
            label = "Kast pommes frites fra bordet",
            icon = "fas fa-trash",
            distance = 2.0,
        },
        store = {
            label = "Legg fra deg spaden",
            icon = "fas fa-hand",
            distance = 2.0,
        }
    },
    
    table_burger = {
        start = {
            label = "Start hamburgerlaging",
            icon = "fa-solid fa-hamburger",
            distance = 3.0,
        },
        cancel = {
            label = "Avbryt hamburgerlaging",
            icon = "fa-solid fa-trash",
            distance = 3.0,
        },
        finish = {
            label = "Fullfør hamburger",
            icon = "fa-solid fa-check",
            distance = 3.0,
        },
        add_patty = {
            label = "Legg til kjøtt",
            icon = "fa-solid fa-minus",
            distance = 3.0,
        },
        add_base = {
            label = "Legg til brødbunn",
            icon = "fa-solid fa-hamburger",
            distance = 3.0,
        }
    },
    
    griddle = {
        cooking = {
            label = "Plasser vare",
            icon = "fas fa-fire-burner",
            distance = 2.0,
        }, 
    },
    
    bin = {
        trash = {
            label = "Kast",
            icon = "fas fa-trash",
            distance = 2.0,
        }
    },
    
    littlecontainers = {
        salad = {
            label = "Legg til salat",
            icon = "fas fa-leaf",
            allowed_items = {"lettuce"}
        },
        tomatoes = {
            label = "Legg til tomater",
            icon = "fa-regular fa-circle",
            allowed_items = {"tomato"}
        },
        cheddar = {
            label = "Legg til cheddar",
            icon = "fas fa-cheese",
            allowed_items = {"cheddar"}
        },
        pickles = {
            label = "Legg til sylteagurk",
            icon = "fas fa-wand-magic",
            allowed_items = {"pickle"}
        },
        onions = {
            label = "Legg til løk",
            icon = "fas fa-tablets",
            allowed_items = {"onion"}
        },
        bacon = {
            label = "Legg til bacon",
            icon = "fas fa-bacon",
            allowed_items = {"bacon"}
        },
        ketchup = {
            label = "Legg til ketchup",
            icon = "fas fa-splotch",
            allowed_items = {"ketchup"}
        },
        mayonnaise = {
            label = "Legg til majones",
            icon = "fas fa-splotch",
            allowed_items = {"mayonnaise"}
        },
    },
    
    containers = {
        meat = {
            label = "Ta kjøtt",
            icon = "fas fa-minus",
            allowed_items = {"patty"}
        }
    },
    
    shared = {
        pickup = {
            label = "Ta opp",
            icon = "fas fa-hand",
            distance = 2.0,
        },
        put_down = {
            label = "Legg ned",
            icon = "fas fa-hand",
            distance = 2.0,
        },
        openInventory = {
            label = "Åpne inventar",
            icon = "fas fa-box-open",
            distance = 2.0,
        }
    },    

    expansions = {},
}