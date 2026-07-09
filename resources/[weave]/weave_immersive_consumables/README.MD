### Immersive Consumables by Weave ###

# FEATURES
- Immersive animated eating and drinking system with props and additional animations and features
- Realistic drunk system with blackout and breathalyzer
- 37 lore friendly customisable items and custom QBCore style icons for them
- Possibility of adding your own items
- Automatic creation of item lists for QBCore and ESX frameworks
- QBCore, ESX and Standalone versions all in one
- Exports and events for custom frameworks

# INSTALLATION

**STEP 1** Add `[weave]` folder to your resources folder

**STEP 2** Add this line to your server.cfg file:
```
  ensure [weave]
```
**STEP 3** Setup configuration in `[weave]\weave_immersive_consumables\custom\shared\config.lua`:

- Set your language by changing `Config.Language` value to "en", "de", "fr" or "ru". ADVANCED USERS ONLY: you can add your language and translations to the
  `Config.Translations` table.

- Set your framework by changing `Config.Framework` value to "QBCore" or "ESX". If you need a standalone version or if you are using your
  own framework, change the value to `nil`. Examples:
```
	Config.Framework = "QBCore"
```
or
```
	Config.Framework = "ESX"
```
or
```
	Config.Framework = nil
```
- You can use commands to consume items and activate the breathalyzer. Set the `Config.TurnCommandsOn` parameter to `true` to use the commands. You can also
  configure the names of the commands by changing `Config.ConsumeCommand` and `Config.BreathalyzerCommand` values.
- You can turn off NPC bartenders by changing `Config.TurnBarsOn` value to `false`.
- You can turn off some of the NPC bartenders by changing `enable` value to `false` in `Config.Bars`

**STEP 4** If you use the QBCore or ESX framework then you need to add new items to the framework. To do this, follow these steps:

  1. Start the server to generate item strings for your framework in your language.
  2. If you are using `ESX`, use `[weave]\weave_immersive_consumables\additional\esxDbItems.sql` to insert items to your database, then copy items
 	for `esx_shops` resource from `[weave]\weave_immersive_consumables\additional\itemsList.lua` and add them to `esx_shops\config.lua`.
  *NOTE* If you are using `ox_inventory`, the list of items will be generated in `[weave]\weave_immersive_consumables\additional\itemsList.lua` before the list of items for shops.

 	If you are using `QBCore`, the items will be added automatically.
  If you want to add them manually, copy item strings at the top of `itemsList.lua` file and paste them into `[qb]\qb-core\shared\items.lua`.
  
  3. Restart the server.

**STEP 5** If you are using `QBCore` then you can use icons from `[weave]\weave_immersive_consumables\additional\icons` for items that don't have the default QBCore icons. To do that, copy all files from `[weave]\weave_immersive_consumables\additional\icons` and paste it to `[qb]\qb-inventory\html\images`

**STEP 6** Enjoy!

# HOW TO USE

- If you are using QBCore or ESX, then put the item to your inventory and use it.
- If a resource is loaded as a standalone resource and the `Config.TurnCommandsOn` parameter is set to `true`, special commands will be available. 
  By default the commands are `/consume` and `/breathalyzer`

## ADVANCED USAGE ##

# ADVANCED CONFIGURING

- Adding buttons to `Config.Buttons`

  Here's the example:
```
   left_mouse = { 24, 257, 69, 92, 346, 106, 142 },
```
  You start with your own name, `left_mouse` for example. Next you need to add an array of input indexes. All the inputs you add to the array will be disabled so you need to add all inputs using the same key or button.
  First input in the array will be used as action control.

  You can find input indexes here:
  https://docs.fivem.net/docs/game-references/controls/

- Adding NPC bartenders to `Config.Bars`
 
  Here's the example:

```
	{
    	enable = true,
    	coords = vector3(1984.23, 3054.46, 46.22),
    	heading = 240.87,
    	bartender = "ig_janet",    	 
    	idle = {lib = "anim@amb@clubhouse@bar@drink@base", anim = "idle_a_bartender"},
    	pour = {lib = "anim@amb@clubhouse@bar@drink@two", anim = "two_bartender", attach = 'bar_b_attach', attachtime = 2000, duration = 5000},
    	blip = 442,
    	color = 46,
    	name = 'YJ',
    	label = 'Yellow Jack'
	},
```  
  * Parameters:
  `enable` - indicates whether this bartender should exist.
  `coords` - vector3 value that contains coordinates of NPC bartender.
  `bartender` - bartender ped model name.
  `heading` - bartender's heading.
  `idle` - idle animation dictionary and name.
  `pour` - pour animation parameters. `lib` - animation dictionary, `anim` - animation name, `attach` - bottle attach mode name, it should be different for
  different animations, `attachtime` - time in ms that must pass before props will be attached. `duration` - how long should animation be played in ms.
  `blip` - blip index. You can explore blips here: https://docs.fivem.net/docs/game-references/blips/
  `color` - blip color index.
  `name` - bar name. Used in `[weave]\weave_immersive_consumables\custom\shared\consumables.lua`.
  `label` - bar label. Displayed in the title of the bar menu.



# ADDING NEW CONSUMABLE ITEMS

- You can find all the consumable items and their settings in the `[weave]\weave_immersive_consumables\custom\shared\consumables.lua` file.

* Here's explanation of all item parameters that you can use:

  `label` - label of the item. You can see it in the inventory or bar menu.
  `image` - name of icon for QBCore inventory.
  `description` - description of the item showing in QBCore inventory.
  `qbWeight` - weight of the item in QBCore inventory.
  `esxWeight` - weight of the item in ESX inventory.
  `itemlist_ignore` - if `true`, item will not be added to the list of items for the framework.
  `bars` - list of names of bars where you can buy this item. Should be an array of strings. Names should match bar names in `Config.Bars`
  `model` - prop model for item.
  `price` - item price both for bars and shops.
  `type` - can be any string. Set it to "bottle" if you want to pour servings of drinks with this item. Set it to "serving" if this item should be a
  serving, poured from some "bottle" type item.
  `hold` - animation used for holding items.
  `attach` - basic attachment parameters for holding animation. Script is using them in `AttachEntityToEntity` native function.
  `secondProp` - table containing the model and parameters for the second prop attachment. For example:
  ```
    secondProp = {model = 'prop_amb_beer_bottle', attach = {bone = 28422, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0}}},
  ```
  `number` - number of sips or bites etc. Script makes one sip or bite every time you press the button or every second if you hold the button.
  `actionSet` - specify it with the value "extra" if you want to add some extra animations. Don't specify it if you only use the `consume` animation.
  `dropWhenOver` - drop or delete prop when number of sips or bites comes to an end. If `true` ped will drop prop, if `false` prop will be deleted.
  `canThrowAway` - if `true` player will have the possibility to throw a prop in front of him.
  `calories` - number of hunger points that can be added for one bite.
  `water` - number of thirst points that can be added for one sip.
  `alcohol` - volume percentage of alcohol.
  `sobering` - amount of sobering effect in terms of volume percentage of alcohol.
  `antistress` - amount of stress relief effect for one bite or sip.
  `parent` - if `type` is specified as "serving" then `parent` must be specified as the name of the parent item of the "bottle" type.
  `buttons` - list of the buttons used with names of actions tied to them and labels.
  `consume` - main action parameters table. Main action works both on press and hold, plays specified animation, adds drunk level, triggers following events:
  - Server events
	`ImmersiveConsumables:server:bite`
	`ImmersiveConsumables:server:sip`
  - Client events
	`ImmersiveConsumables:client:relieveStress`

  * Parameters:
	`animation` - contains `lib` and `anim` which is the dictionary name and animation name for `TaskPlayAnim` native.
	`vehAnimation` - contains attachment and animation parameters for driver and passengers to use in the vehicle. Example (from `w_cigarette` item):
	```
  	vehAnimation = {
      	driver = {lib = 'amb@code_human_in_car_mp_actions@smoke@std@ds@base', anim = 'idle_a'},
      	pass = {lib = 'amb@code_human_in_car_mp_actions@smoke@std@ps@base', anim = 'idle_a'},
      	attach = {bone = 28422, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0}},
  	}
	```

  `pour` - pour action parameters table. Pouring available for items with `type` specified as "bottle".
  * Parameters:
	`item` - item you get after pouring. This item should have `type` specified as "serving" and `parent` as the source item name.
	`model` - child item prop model name.
	`b_attach` - bottle (source item) attachment parameters for pouring animation.
	`g_attach` - glass (child item) attachment parameters for pouring animation.
	`bar_b_attach` - NPC bartender bottle attachment parameters (bartender uses its own pouring animation).
	`animation` - pouring animation.
	`duration` - desired duration of pouring animation in milliseconds. When the time is over, animation will stop and
	item will be changed to child item

  `scenario` - name of scenario action. After using scenario action you will not be able to use other actions until you use a new item.
  You can stop the scenario by pressing the key specified in Config.CancelScenarioButton (F2 by default).

  `ptfxEffect` - particle effect parameters table. Effect starts immediately when the player uses an item. Effect can be attached to prop or ped.
  * Parameters:
	`ptfxLib` - particle effect dictionary.
	`ptfxName` - particle effect name.
	`ptfxPlacement` - particle effect placement parameters. These parameters will be used in `StartNetworkedParticleFxLoopedOnEntityBone` native as offset and rotation parameters.
	`useProp` - if `true` then effect will be attached to prop, if `false` or not specified, it will be attached to ped.
	`bone` - name of the bone to attach effect to. If not specified, "VFX" bone will be used.

- You can also find other actions like `smoke1`, `drink1` for example. If you specified `actionSet` as "extra" then you can add your own actions.
  These custom actions can play animations and attach props to other bones. You can specify your custom action like this:
```
  myCustomAction = {
  	animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'},
  	attach = {bone = 28422, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0}}, -- new attachment parameters for the first prop
    secondAttach = {bone = 26612, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0}}, -- new attachment parameters for the second prop
  },
```
  This action will attach prop to the right hand and play animation as you press the button and return everything to "hold" animation and attachment settings
  if you press the button a second time.
  Then you can add a button for it this way in `buttons`:
```
  {
  	label = "My custom action",
  	button = "k_key",
  	action = "myCustomAction",
  },
```  
- Other important thing that you can add to the `buttons` array is the `putback` action button. If you are using the QBox framework, then adding this button will allow you to put the item back to the inventory in its current state (half-empty bottles of alcohol, for example). Example: 
```
  {
    label = Config.Translation[Config.Language].putback,
    button = 'f7',
    action = 'putback'
  }, 
```


# EXPORTS

- You can get number and string values of blood alcohol content:
```
local bac, bacString = exports['weave_immersive_consumables']:CheckAlcohol()
```
- You can force the character to drop the consumable item using this function:
```
exports['weave_immersive_consumables']:DropConsumableItem()
```

# CLIENT EVENTS

# Events triggered by the script:
- This event is triggered when notification needs to be displayed if `Config.Framework` is `nil`. By default, it is used in custom\eventHandlers.lua to display notification via FiveM native functions.
```
AddEventHandler('ImmersiveConsumables:client:notification', function(message)
end)
```  

- This event is triggered when the character becomes sober. By default, it is used in custom\EventHandlers.lua to change
  the walking style.  
```
AddEventHandler('ImmersiveConsumables:client:characterIsSober', function()
end)
```
- This event is triggered when a player uses an item or takes it from another player. This event has a callback function with one boolean parameter `canConsume`.
If `canConsume` is `true` then the player will use the item. By default, it is used in custom\EventHandlers.lua to prevent using items when a character is dead.
```
AddEventHandler('ImmersiveConsumables:client:checkIfCanConsume', function(cb)
  local canConsume = true
  cb(canConsume)
end)
```
- This event is triggered when the breathalyzer interface is opened.
```
AddEventHandler('ImmersiveConsumables:client:alcotesterNuiOpened', function()
end)
```

- This event is triggered when the breathalyzer interface is closed.
```
AddEventHandler('ImmersiveConsumables:client:alcotesterNuiClosed', function()
end)
```
- This event is triggered when the player uses `consume` action. Callback function arguments contains item data table and number of remaining sips/bites/etc.
```
  AddEventHandler('ImmersiveConsumables:client:consume', function(itemData, number)
  end)
```
- This event is triggered when there's no remaining sips/bites/etc. Callback function argument contains item data table.
```
  AddEventHandler('ImmersiveConsumables:client:consumed', function(currentItem)  
  end)
```
- This event is triggered when the player uses the `consume` action of an item that has the `antistress` value specified in custom\consumables.lua. By default, it is
  used in custom\eventHandlers.lua to relieve stress in the QBCore framework.
```
AddEventHandler('ImmersiveConsumables:client:relieveStress', function(antistress)
end)
```

- This event is triggered when the player uses `consume` action of items that have `alcohol` value specified in custom\consumables.lua. By default, it is
  used in custom\eventHandlers.lua to set evidence in the QBCore framework.
```
AddEventHandler('ImmersiveConsumables:client:drunk', function(alcohol)
end)
```

# Events you can trigger:

- If you use custom framework, you can use item by triggering this event
```
TriggerEvent('ImmersiveConsumables:client:useItem', itemName)
```

- You can sober up the player using this event. By default, it is
  used in custom\eventHandlers.lua to sober up the player when he is revived.
```
TriggerEvent('ImmersiveConsumables:client:sober')
```

# OTHER CONFIGURABLE FILES

- If you are using different or custom frameworks, you can configure resource for your needs by making changes in

  `[weave]\weave_immersive_consumables\custom\shared\eventHandlers.lua`
  and
  `[weave]\weave_immersive_consumables\custom\server\items.lua`

  In these files you can find logic behind making usable items and linking their functions to frameworks.

- Also you can link NPC bartenders to your framework by making changes in `[weave]\weave_immersive_consumables\custom\server\bars.lua`
