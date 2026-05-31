ShiftLienLink = {}

ShiftLienLink.App = {
    identifier = 'shift_lienlink',
    name = 'LienLink',
    description = 'Bestilling og levering av varer til bedrifter.',
    icon = 'nui://shift_lienlink/ui/lienlink.png'
}

ShiftLienLink.LienLinkJob = 'lienlink'
ShiftLienLink.ArrivalDistance = 35.0
ShiftLienLink.BoxOpenTime = 6500
ShiftLienLink.ShopIdPrefix = 'shift_lienlink_company_'
ShiftLienLink.ShopInteractDistance = 2.0

ShiftLienLink.Companies = {
    {
        job = 'mechanic2',
        name = 'Hayes Auto',
        address = 'Hayes Auto, LS Customs',
        coords = vec3(-336.6, -134.3, 39.0),
        shop = {
            coords = vec3(1120.56, -1324.13, 34.96),
            label = 'Auto exotic - Hayes',
            target = {
                loc = vec3(1120.56, -1324.13, 33.16),
                length = 1.8,
                width = 1.2,
                heading = 88.8,
                minZ = 31.36,
                maxZ = 35.36,
                distance = 6
            }
        },
        business = 'mechanic',
        image = 'https://cdn-icons-png.flaticon.com/128/1995/1995470.png'
    },
    {
        job = 'mechanic',
        name = 'Auto',
        address = 'LS Customs',
        coords = vec3(-336.6, -134.3, 39.0),
        shop = {
            coords = vec3(1120.56, -1324.13, 34.96),
            label = 'Auto exotic - Hayes',
            target = {
                loc = vec3(1120.56, -1324.13, 33.16),
                length = 1.8,
                width = 1.2,
                heading = 88.8,
                minZ = 31.36,
                maxZ = 35.36,
                distance = 6
            }
        },
        business = 'mechanic',
        image = 'https://cdn-icons-png.flaticon.com/128/1995/1995470.png'
    },
    {
        job = 'pizzathis',
        name = 'PizzaThis',
        address = 'PizzaThis',
        coords = vec3(-1514.25, -905.68, 10.05),
        shop = {
            coords = vec3(1133.43, -1315.98, 34.96),
            label = 'Pizza this',
            target = {
                loc = vec3(1133.43, -1315.98, 33.05),
                length = 2.0,
                width = 1.0,
                heading = 279.22,
                minZ = 31.16,
                maxZ = 35.16,
                distance = 6
            }
        },
        business = 'pizza',
        image = 'https://cdn-icons-png.flaticon.com/128/17673/17673020.png'
    }
}

ShiftLienLink.Catalog = {
    {
        item = 'pizza_box_box',
        label = 'Pizzabokser - kartong',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 250,
        contents = { { item = 'pizza_box', count = 10 } }
    },
    {
        item = 'dough_box',
        label = 'Pizzadeig - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 300,
        contents = { { item = 'dough', count = 10 } }
    },
    {
        item = 'pepperoni_box',
        label = 'Pepperoni - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 340,
        contents = { { item = 'pepperoni', count = 10 } }
    },
    {
        item = 'mushroom_box',
        label = 'Sopp - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 260,
        contents = { { item = 'mushroom', count = 10 } }
    },
    {
        item = 'sausage_box',
        label = 'Pizzapolse - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 300,
        contents = { { item = 'sausage', count = 10 } }
    },
    {
        item = 'artichoke_box',
        label = 'Artisjokk - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 260,
        contents = { { item = 'artichoke', count = 10 } }
    },
    {
        item = 'ham_box',
        label = 'Skinke - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 300,
        contents = { { item = 'ham', count = 10 } }
    },
    {
        item = 'rawham_box',
        label = 'Ra skinke - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 300,
        contents = { { item = 'rawham', count = 10 } }
    },
    {
        item = 'olive_box',
        label = 'Oliven - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 240,
        contents = { { item = 'olive', count = 10 } }
    },
    {
        item = 'pepper_box',
        label = 'Paprika - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 240,
        contents = { { item = 'pepper', count = 10 } }
    },
    {
        item = 'wurstel_box',
        label = 'Wurstel - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 300,
        contents = { { item = 'wurstel', count = 10 } }
    },
    {
        item = 'basil_box',
        label = 'Basilikum - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 180,
        contents = { { item = 'basil', count = 10 } }
    },
    {
        item = 'rucola_box',
        label = 'Rucola - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 180,
        contents = { { item = 'rucola', count = 10 } }
    },
    {
        item = 'tuna_box',
        label = 'Tunfisk - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 320,
        contents = { { item = 'tuna', count = 10 } }
    },
    {
        item = 'fries_pizza_box',
        label = 'Pizza fries - boks',
        category = 'Pizza',
        businesses = { 'pizza' },
        price = 300,
        contents = { { item = 'fries_pizza', count = 10 } }
    },
    {
        item = 'kebab_spit_box',
        label = 'Kebabkjott - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 450,
        contents = { { item = 'kebab_spit', count = 10 } }
    },
    {
        item = 'pita_box',
        label = 'Pita - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 200,
        contents = { { item = 'pita', count = 10 } }
    },
    {
        item = 'doner_kebab_pita_box',
        label = 'Doner kebab pita - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 350,
        contents = { { item = 'doner_kebab_pita', count = 10 } }
    },
    {
        item = 'doner_kebab_wrap_box',
        label = 'Doner kebab wrap - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 350,
        contents = { { item = 'doner_kebab_wrap', count = 10 } }
    },
    {
        item = 'wrap_box',
        label = 'Wrap - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 200,
        contents = { { item = 'wrap', count = 10 } }
    },
    {
        item = 'mais_box',
        label = 'Mais - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 180,
        contents = { { item = 'mais', count = 10 } }
    },
    {
        item = 'yogurt_box',
        label = 'Yogurt saus - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 200,
        contents = { { item = 'yogurt', count = 10 } }
    },
    {
        item = 'topopicanto_box',
        label = 'Topopicanto saus - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 200,
        contents = { { item = 'topopicanto', count = 10 } }
    },
    {
        item = 'frozen_falafels_box',
        label = 'Frosne falafler - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 280,
        contents = { { item = 'frozen_falafels', count = 10 } }
    },
    {
        item = 'falafels_box',
        label = 'Falafler - boks',
        category = 'Kebab',
        businesses = { 'kebab' },
        price = 280,
        contents = { { item = 'falafels', count = 10 } }
    },
    {
        item = 'service_box',
        label = 'Servicepakke - boks',
        category = 'Mekaniker',
        businesses = { 'mechanic' },
        price = 1200,
        contents = {
            { item = 'engine_oil', count = 2 },
            { item = 'tyre_replacement', count = 2 },
            { item = 'brakepad_replacement', count = 2 },
            { item = 'air_filter', count = 2 },
            { item = 'spark_plug', count = 4 }
        }
    },
    {
        item = 'motor_box',
        label = 'Motorpakke - boks',
        category = 'Mekaniker',
        businesses = { 'mechanic' },
        price = 4500,
        contents = {
            { item = 'i4_engine', count = 1 },
            { item = 'v6_engine', count = 1 },
            { item = 'v8_engine', count = 1 }
        }
    },
    {
        item = 'drivetrain_box',
        label = 'Drivetrain - boks',
        category = 'Mekaniker',
        businesses = { 'mechanic' },
        price = 3200,
        contents = {
            { item = 'awd_drivetrain', count = 1 },
            { item = 'rwd_drivetrain', count = 1 },
            { item = 'fwd_drivetrain', count = 1 }
        }
    },
    {
        item = 'ev_box',
        label = 'EV - boks',
        category = 'Mekaniker',
        businesses = { 'mechanic' },
        price = 3600,
        contents = {
            { item = 'ev_motor', count = 1 },
            { item = 'ev_battery', count = 1 },
            { item = 'ev_coolant', count = 2 }
        }
    },
    {
        item = 'tuning_box',
        label = 'Tuning - boks',
        category = 'Mekaniker',
        businesses = { 'mechanic' },
        price = 2800,
        contents = {
            { item = 'turbocharger', count = 1 },
            { item = 'drift_tuning_kit', count = 1 },
            { item = 'ceramic_brakes', count = 1 }
        }
    },
    {
        item = 'cosmetic_box',
        label = 'Kosmetikk - boks',
        category = 'Mekaniker',
        businesses = { 'mechanic' },
        price = 1500,
        contents = {
            { item = 'cosmetic_part', count = 4 },
            { item = 'respray_kit', count = 1 },
            { item = 'vehicle_wheels', count = 1 }
        }
    },
    {
        item = 'kontroll_box',
        label = 'Kontrollutstyr - boks',
        category = 'Mekaniker',
        businesses = { 'mechanic' },
        price = 1100,
        contents = {
            { item = 'lighting_controller', count = 1 },
            { item = 'stancing_kit', count = 1 }
        }
    }
}

ShiftLienLink.BoxItems = {}

for _, catalogItem in ipairs(ShiftLienLink.Catalog) do
    ShiftLienLink.BoxItems[catalogItem.item] = {
        label = catalogItem.label,
        contents = catalogItem.contents
    }
end
