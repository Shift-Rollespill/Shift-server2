-- Check general for descriptions
Config.CookingItems = {
    ["KebabSpit"] = {
        duration = 60000
    },
    ["KebabPita"] = {
        duration = 60000
    },
    ["KebabWrap"] = {
        duration = 60000
    },
    ["KebabFalafel"] = {
        duration = 60000
    },
}

Config.Interactions = {
    expansions = {
        kebab = {
            containers = {
                bigmeat = {
                    take = {
                        label = Translate("kebab_take_spit"),
                        icon = "fas fa-hands-holding",
                        distance = 2.0,
                    },
                    store = {
                        label = Translate("kebab_store_spit"),
                        icon = "fas fa-hand-holding",
                        distance = 2.0
                    },

                    allowed_items = { "kebab_spit" }
                },
            },

            littlecontainers = {
                pickles = {
                    label = Translate("add_pickles_hamburger"),
                    icon = "fas fa-wand-magic",
                    allowed_items = { "pickle" }
                },
                tomatoes = {
                    label = Translate("add_tomatoes_hamburger"),
                    icon = "fa-regular fa-circle",
                    allowed_items = { "tomato" }
                },
                salads = {
                    label = Translate("add_lettuce_hamburger"),
                    icon = "fas fa-leaf",
                    allowed_items = { "lettuce" }
                },
                mais = {
                    label = Translate("add_mais"),
                    icon = "fas fa-wheat-awn",
                    allowed_items = { "mais" }
                },
                ketchup = {
                    label = Translate("add_ketchup_hamburger"),
                    icon = "fas fa-splotch",
                    allowed_items = {}
                },
                mayonnaise = {
                    label = Translate("add_mayonnaise_hamburger"),
                    icon = "fas fa-splotch",
                    allowed_items = {}
                },
                yogurt = {
                    label = Translate("add_yogurt"),
                    icon = "fas fa-splotch",
                    allowed_items = { "yogurt" }
                },
                topopicanto = {
                    label = Translate("add_hotsauce"),
                    icon = "fas fa-pepper-hot",
                    allowed_items = { "topopicanto" }
                },
                onions = {
                    label = Translate("add_onions_hamburger"),
                    icon = "fas fa-tablets",
                    allowed_items = { "onion" }
                }
            },

            bread_grill = {
                pita = {
                    label = Translate("kebab_grill_bread_pita"),
                    icon = "fas fa-burn",
                    distance = 2.0,
                    items = { "pita" }
                },
                wrap = {
                    label = Translate("kebab_grill_bread_wrap"),
                    icon = "fas fa-burn",
                    distance = 2.0,
                    items = { "wrap" }
                }
            },

            meat_grill = {
                add_kebab = {
                    label = Translate("add_doner_kebab"),
                    icon = "fas fa-bacon",
                    distance = 2.0
                }
            },

            kebab_spit = {
                cut = {
                    label = Translate("kebab_cut_spit"),
                    icon = "fas fa-scissors",
                    distance = 2.0
                }
            },

            table_falafels = {
                box = {
                    label = Translate("table_falafels_insert_falafels"),
                    icon = "fas fa-box",
                    distance = 2.0,
                },
                refill = {
                    label = Translate("refill_falafels_shovel"),
                    icon = "fas fa-hand",
                    distance = 2.0,
                },
                paper = {
                    label = Translate("drop_falafels_on_table"),
                    icon = "fas fa-arrow-down",
                    distance = 2.0,
                },
                paper_clear = {
                    label = Translate("trash_falafels_from_table"),
                    icon = "fas fa-trash",
                    distance = 2.0,
                },
                store = {
                    label = Translate("put_down_shovel"),
                    icon = "fas fa-hand",
                    distance = 2.0,
                }
            },
        }
    }
}

Config.Kitchens = {
    ["mxc-kebab"] = {
        jobs = {
            -- ["mechanic"] = 1, -- [job_name] = job_grade
            -- ["mechanic2"] = 1
            --
            -- OR
            --
            -- "mechanic", -- job_name
            -- "mechanic2"
        },
        required = {
            expansion = "kebab"
        },
        exec = function()
            --VESPUCCI
            CreateKebabSpitContainer(vec3(-1266.44458, -1198.45569, 5.491096), vec3(0.0, 0.0, 20.00))
            CreateKebabSpitContainer(vec3(-1265.48584, -1198.10669, 5.491096), vec3(0.0, 0.0, 20.00))
            CreateKebabMeatGrill(vec3(-1262.689, -1204.59583, 5.27635431), vec3(0.0, 0.0, -70.00))
            CreateKebabMeatGrill(vec3(-1262.45325, -1205.24365, 5.27635431), vec3(0.0, 0.0, -70.00))
            CreateKebabBreadGrill(vec3(-1262.07239, -1206.33459, 5.27635336), vec3(0.0, 0.0, -70.00))
            CreateLittleContainerPickles(vec3(-1264.91016, -1205.96545, 5.258962), vec3(0.0, 0.0, 110.0))
            CreateLittleContainerTomatoes(vec3(-1265.00708, -1205.69873, 5.258962), vec3(0.0, 0.0, 110.0))
            CreateLittleContainerSalads(vec3(-1265.10413, -1205.43213, 5.258962), vec3(0.0, 0.0, 110.0))
            CreateLittleContainerMais(vec3(-1265.1991, -1205.17151, 5.258962), vec3(0.0, 0.0, 110.0))
            CreateLittleContainerMayonnaise(vec3(-1264.87952, -1205.05542, 5.258962), vec3(0.0, 0.0, 110.0))
            CreateLittleContainerKetchup(vec3(-1264.78455, -1205.31616, 5.258962), vec3(0.0, 0.0, 110.0))
            CreateLittleContainerYogurt(vec3(-1264.687, -1205.58264, 5.25896), vec3(0.0, 0.0, 110.0))
            CreateLittleContainerTopopicanto(vec3(-1264.59058, -1205.84912, 5.258962), vec3(0.0, 0.0, 110.0))
            CreateLittleContainerOnions(vec3(-1264.65466, -1206.17285, 5.258962), vec3(0.0, 0.0, 110.0))
            CreateFryer(vec3(-1263.3584, -1203.13708, 5.16350365), vec3(0.0, 0.0, -160.00), {
                tableHidden = true,
            })
            CreateFryer(vec3(-1263.07568, -1203.91357, 5.16350365), vec3(0.0, 0.0, -160.00), {
                tableHidden = true,
            })
            CreateDropTable(vec3(-1266.6947, -1202.6333, 4.70733356), vec3(0.0, 0.0, 110), {
                tableHidden = true,
            })

            CreateBin(vec3(-1266.21338, -1201.49231, 4.37688065), vec3(0.0, 0.0, 110.0))

            --VINEWOOD
            CreateKebabSpitContainer(vec3(306.3512, -716.467834, 29.4397831), vec3(0.0, 0.0, 160.00))
            CreateKebabSpitContainer(vec3(305.392426, -716.118835, 29.4397831), vec3(0.0, 0.0, 160.00))
            CreateKebabMeatGrill(vec3(307.420959, -709.3502, 29.2250385), vec3(0.0, 0.0, 70.00))
            CreateKebabMeatGrill(vec3(307.656769, -708.7022, 29.2250385), vec3(0.0, 0.0, 70.00))
            CreateKebabBreadGrill(vec3(308.066284, -707.621643, 29.2250385), vec3(0.0, 0.0, 70.00))
            CreateLittleContainerPickles(vec3(310.00293, -709.728638, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateLittleContainerTomatoes(vec3(309.90564, -709.995239, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateLittleContainerSalads(vec3(309.808563, -710.261841, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateLittleContainerMais(vec3(309.713959, -710.522644, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateLittleContainerMayonnaise(vec3(309.394562, -710.406, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateLittleContainerKetchup(vec3(309.489349, -710.145264, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateLittleContainerYogurt(vec3(309.585938, -709.8784, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateLittleContainerTopopicanto(vec3(309.68338, -709.612244, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateLittleContainerOnions(vec3(309.9404, -709.405457, 29.2076473), vec3(0.0, 0.0, -110.0))
            CreateFryer(vec3(306.996155, -710.8978, 29.1121883), vec3(0.0, 0.0, -20.00), {
                tableHidden = true,
            })
            CreateFryer(vec3(307.278778, -710.121338, 29.1121883), vec3(0.0, 0.0, -20.00), {
                tableHidden = true,
            })
            CreateDropTable(vec3(309.227966, -713.428345, 28.65602), vec3(0.0, 0.0, -110), {
                tableHidden = true,
            })

            CreateBin(vec3(308.127228, -713.9912, 28.3261147), vec3(0.0, 0.0, -110.0))

            --PALETOBAY
            CreateKebabSpitContainer(vec3(-168.972946, 6330.884, 31.6931648), vec3(0.0, 0.0, -135.00))
            CreateKebabSpitContainer(vec3(-169.695175, 6330.162, 31.6931648), vec3(0.0, 0.0, -135.00))
            CreateKebabMeatGrill(vec3(-174.971649, 6334.862, 31.4784241), vec3(0.0, 0.0, 135.00))
            CreateKebabMeatGrill(vec3(-175.458374, 6335.34961, 31.4784241), vec3(0.0, 0.0, 135.00))
            CreateKebabBreadGrill(vec3(-176.266022, 6336.17725, 31.4784241), vec3(0.0, 0.0, 135.00))
            CreateLittleContainerPickles(vec3(-173.538925, 6337.042, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateLittleContainerTomatoes(vec3(-173.337372, 6336.84033, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateLittleContainerSalads(vec3(-173.135849, 6336.639, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateLittleContainerMais(vec3(-172.940186, 6336.44434, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateLittleContainerMayonnaise(vec3(-173.180923, 6336.204, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateLittleContainerKetchup(vec3(-173.377319, 6336.40039, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateLittleContainerYogurt(vec3(-173.577927, 6336.60059, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateLittleContainerTopopicanto(vec3(-173.7782, 6336.80127, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateLittleContainerOnions(vec3(-173.8568, 6337.122, 31.461031), vec3(0.0, 0.0, -45.00))
            CreateFryer(vec3(-173.749039, 6333.82227, 31.365572), vec3(0.0, 0.0, 45.00), {
                tableHidden = true,
            })
            CreateFryer(vec3(-174.333664, 6334.40625, 31.365572), vec3(0.0, 0.0, 45.00), {
                tableHidden = true,
            })
            CreateDropTable(vec3(-170.512512, 6334.775, 30.9094028), vec3(0.0, 0.0, -45.00), {
                tableHidden = true,
            })

            CreateBin(vec3(-170.467, 6333.539, 30.579), vec3(0.0, 0.0, -45.0))

            --MIRROR PARK
            CreateKebabSpitContainer(vec3(1134.07507, -458.841431, 67.10711), vec3(0.0, 0.0, 165.00))
            CreateKebabMeatGrill(vec3(1134.49219, -451.649963, 66.89236), vec3(0.0, 0.0, 75.00))
            CreateKebabMeatGrill(vec3(1134.659, -451.009064, 66.89236), vec3(0.0, 0.0, 75.00))
            CreateKebabBreadGrill(vec3(1135.03381, -449.88205, 66.89236), vec3(0.0, 0.0, 75.00))
            CreateLittleContainerPickles(vec3(1137.12549, -451.809479, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateLittleContainerTomatoes(vec3(1137.05261, -452.0836, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateLittleContainerSalads(vec3(1136.97888, -452.35733, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateLittleContainerMais(vec3(1136.907, -452.6254, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateLittleContainerMayonnaise(vec3(1136.57849, -452.537476, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateLittleContainerKetchup(vec3(1136.65, -452.269867, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateLittleContainerYogurt(vec3(1136.723, -451.995, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateLittleContainerTopopicanto(vec3(1136.79724, -451.721558, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateLittleContainerOnions(vec3(1137.0354, -451.493134, 66.87497), vec3(0.0, 0.0, -105.0))
            CreateFryer(vec3(1134.23157, -453.237, 66.77951), vec3(0.0, 0.0, -15.00), {
                tableHidden = true,
            })
            CreateFryer(vec3(1134.44543, -452.438934, 66.77951), vec3(0.0, 0.0, -15.00), {
                tableHidden = true,
            })
            CreateDropTable(vec3(1136.69275, -455.566, 66.32339), vec3(0.0, 0.0, -105), {
                tableHidden = true,
            })

            CreateBin(vec3(1135.59668, -456.242737, 65.99222), vec3(0.0, 0.0, 75.0))
        end
    }
}

Config.Items = {
    ["doner_kebab_pita"] = {
        usable = true,
        server = function(source, item)
            Inventory.RemoveItem(source, item.name, 1, nil, item.slot)
        end,
        client = function(item)
            local kebab, content = CreateKebabItem(item)
            local netId = NetworkGetNetworkIdFromEntity(PlayerPedId())

            TaskEasyPlayAnim("mp_player_inteat@burger", "mp_player_int_eat_burger_fp")
            AttachKebabItem(kebab, item)

            Citizen.Wait(5000)

            DeleteKebabItem(kebab, content)
            ClearPedTasks(PlayerPedId())

            Status.UpdatePlayerStatus({
                ["hunger"] = math.lerp(5, 30, (item.metadata.durability or 0) / 100) -- Hunger from 5 to 30 (5 = 0%, 30 = 100%) based on durability
            })
        end
    },
    ["doner_kebab_wrap"] = {
        usable = true,
        server = function(source, item)
            Inventory.RemoveItem(source, item.name, 1, nil, item.slot)
        end,
        client = function(item)
            local kebab, content = CreateKebabItem(item)
            local netId = NetworkGetNetworkIdFromEntity(PlayerPedId())

            TaskEasyPlayAnim("mp_player_inteat@burger", "mp_player_int_eat_burger_fp")
            AttachKebabItem(kebab, item)

            Citizen.Wait(5000)

            DeleteKebabItem(kebab, content)
            ClearPedTasks(PlayerPedId())

            Status.UpdatePlayerStatus({
                ["hunger"] = math.lerp(5, 30, (item.metadata.durability or 0) / 100) -- Hunger from 5 to 30 (5 = 0%, 30 = 100%) based on durability
            })
        end
    },
    ["falafels"] = {
        usable = true,
        server = function(source, item)
            Inventory.RemoveItem(source, item.name, 1, nil, item.slot)
        end,
        client = function(item)
            TaskEasyPlayAnim("eat@falafel@fries", "falafel")
            local netId = CreateFoodObject("mxc_kitchen_prop_kebab_falafels_boxed_", item.metadata.cookingRatio, 28422, vec3(0,0,0), vec3(0,0,0))
            local netIdHand = CreateFoodObject("mxc_kitchen_prop_kebab_falafels_hand_", item.metadata.cookingRatio, 0x49D9, vec3(0.14,0.04,0.05), vec3(0,0,0))
            Server.StartEatingAnimFafelsFries(netIdHand)

            Citizen.Wait(5000)

            UtilityNet.DeleteEntity(netId)
            UtilityNet.DeleteEntity(netIdHand)
            ClearPedTasks(PlayerPedId())

            Status.UpdatePlayerStatus({
                ["hunger"] = math.lerp(5, 30, (item.metadata.durability or 0) / 100) -- Hunger from 5 to 30 (5 = 0%, 30 = 100%) based on durability
            })
        end
    },
}
