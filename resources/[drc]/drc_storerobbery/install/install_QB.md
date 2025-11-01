QBCORE INSTALL QUIDE

1. Download all dependencies!
    Dependencies:
    ox_lib | https://github.com/overextended/ox_lib
    es_extended / qb-core / qbox
    qtarget / qb-target / ox_target
    lockpick | https://github.com/baguscodestudio/lockpick

2. Add Images to your inventory
    qb-inventory > html > images
    Paste images from folder images to qb-inventory > html > images 

3. Add Items to your inventory
    qb-core > shared.lua
    ["apple_juice"] = {name = "apple_juice", label = "Apple Juice", weight = 5, type = "item", image = "apple_juice.png", unique = false, useable = true, shouldClose = true},
    ["beer_box"] = {name = "beer_box", label = "Beer Box", weight = 20, type = "item", image = "beer_box.png", unique = false, useable = true, shouldClose = true},
    ["cig_pack"] = {name = "cig_pack", label = "Cigarette Pack", weight = 5, type = "item", image = "cig_pack.png", unique = false, useable = true, shouldClose = true},
    ["coke"] = {name = "coke", label = "Coke", weight = 5, type = "item", image = "coke.png", unique = false, useable = true, shouldClose = true},
    ["diamond"] = {name = "diamond", label = "Diamond", weight = 1, type = "item", image = "diamond.png", unique = false, useable = true, shouldClose = true},
    ["drill"] = {name = "drill", label = "Drill", weight = 10, type = "item", image = "drill.png", unique = false, useable = true, shouldClose = true},
    ["ecola_big"] = {name = "ecola_big", label = "E-Cola Bottle", weight = 10, type = "item", image = "ecola_big.png", unique = false, useable = true, shouldClose = true},
    ["ecola_small"] = {name = "ecola_small", label = "E-Cola Can", weight = 5, type = "item", image = "ecola_small.png", unique = false, useable = true, shouldClose = true},
    ["fishsticks"] = {name = "fishsticks", label = "Fish Sticks", weight = 5, type = "item", image = "fishsticks.png", unique = false, useable = true, shouldClose = true},
    ["flour"] = {name = "flour", label = "Flour Bag", weight = 5, type = "item", image = "flour.png", unique = false, useable = true, shouldClose = true},
    ["gold"] = {name = "gold", label = "Gold Bar", weight = 5, type = "item", image = "gold.png", unique = false, useable = true, shouldClose = true},
    ["champ"] = {name = "champ", label = "Champagne", weight = 5, type = "item", image = "champ.png", unique = false, useable = true, shouldClose = true},
    ["chips"] = {name = "chips", label = "Potato Chips", weight = 5, type = "item", image = "chips.png", unique = false, useable = true, shouldClose = true},
    ["jewels"] = {name = "jewels", label = "Jewels", weight = 5, type = "item", image = "jewels.png", unique = false, useable = true, shouldClose = true},
    ["mayo"] = {name = "mayo", label = "Mayonnaise Jar", weight = 5, type = "item", image = "mayo.png", unique = false, useable = true, shouldClose = true},
    ["milk"] = {name = "milk", label = "Milk Bottle", weight = 10, type = "item", image = "milk.png", unique = false, useable = true, shouldClose = true},
    ["mustard"] = {name = "mustard", label = "Mustard", weight = 5, type = "item", image = "mustard.png", unique = false, useable = true, shouldClose = true},
    ["orange_big"] = {name = "orange_big", label = "Large Orange", weight = 5, type = "item", image = "orange_big.png", unique = false, useable = true, shouldClose = true},
    ["seafood"] = {name = "seafood", label = "Seafood Package", weight = 10, type = "item", image = "seafood.png", unique = false, useable = true, shouldClose = true},
    ["sprunk_big"] = {name = "sprunk_big", label = "Sprunk Bottle", weight = 10, type = "item", image = "sprunk_big.png", unique = false, useable = true, shouldClose = true},
    ["sweetcorn"] = {name = "sweetcorn", label = "Sweet Corn", weight = 5, type = "item", image = "sweetcorn.png", unique = false, useable = true, shouldClose = true},
    ["tablet"] = {name = "tablet", label = "Tablet", weight = 5, type = "item", image = "tablet.png", unique = false, useable = true, shouldClose = true},
    ["weld_set"] = {name = "weld_set", label = "Welding Set", weight = 15, type = "item", image = "weld_set.png", unique = false, useable = true, shouldClose = true},
    ["hack_set"] = {name = "hack_set", label = "Hacking Set", weight = 15, type = "item", image = "hack_set.png", unique = false, useable = true, shouldClose = true},
    ["fingerprint_tape"] = {name = "fingerprint_tape", label = "Fingerprint collector", weight = 15, type = "item", image = "fingerprint_tape.png", unique = false, useable = true, shouldClose = true},
    ["crowbar"] = {name = "crowbar", label = "Crowbar", weight = 15, type = "item", image = "crowbar.png", unique = false, useable = true, shouldClose = true},
    ["plan"] = {name = "plan", label = "Plan", weight = 15, type = "item", image = "plan.png", unique = false, useable = true, shouldClose = true},


4. add ensure drc_houserobbery into your server.cfg (make sure to start it after ox_lib and your target system!)

5. Enjoy your new houserobbery script from DRC SCRIPTS!