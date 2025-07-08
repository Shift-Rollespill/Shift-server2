## Changelog

## 2.0.01:
	- Add support for jim-blipcontroller
		- New config options
	- Add support for jim-imagedisplay
	- Change built in `jim-payments` trigger to `jim_bridge` `billPlayer()` function
		- This includes a new config option, if not set it will default to `jim-payments`
	- Change built in "qb-bossmenu" trigger event to `jim_bridge` `openBossMenu()`
		- This detects what bossmenu you have started

## v2.0:
- Multiframework Update
- Now works with `QB-Core`, `QBOX`, `OXCore`, `ESX` (if using ox_lib + ox_inventory)
- Full rewrite
- Better Multi Location support
	- Locations are now loaded in files in `/locations`
- Added the ability to craft from a stash
	- I have added a preset to the location, but it is disabled by default
	- They need to match the name of a created stash
- Added drawText prompt for when sitting in a chair on how to stand up
- Support for custom blip preview images in the pause menu map.
	- This requires the script `blip_info` to be running in your server (https://github.com/jimathy/blip_info)
	- If you dont have one added it will default to the payment logo image, if that isnt set it wont show anything.
	- Custom images can be any size but recommended to be 512x256 png's

## v1.7.7:
- Tidy up and minor fixes
- Better handling of adding jim-consumables items though server events
- Improved startup event to detect missing jobs better
- Improved Crafting Events
	- Handle missing items better
	- Inventory's now lock and unlock when crafting
	- Lock players in place when crafting
	- Make animation loop to get around animations ending before progressbars
- Fix money prop not going in strippers hands when paid
- Fixed duplicate jobCheck() event, and fixed the locale error for it
- Fix coffee maker not being usable, this was due to a removed event. Sorry.
- Added crafting camera, toggle this in the config

## v1.7.6:
- Optimizations, less memory usage
	- `GetCoreObject()` removed from every file and moved to bottom of config.lua to optimise memory usage
- Add/Fix Multicraft events
- Improve urinal animation and functions
- Tided up a few progressbar functions
- Added Config option toggle for ingame native music playing (DisableMusic)
	- To turn audio back on, disable this and restart game
- Added clock in locations to cash registers for convenience

## v1.7.5:
- Fix ProgressBars stopping player movement
- Fix Config.JacuzziStress not doing anything
- Fix Jacuzzis not showing up when they should have

## v1.7.4:
- Split-Stack item exploit fix
- Optional: Support for new `Jim-Consumables` automated item adding events
	- (Start `jim-consumables` BEFORE this script and set `Config.JimConsumables` to `true` for it to work)
	- (https://github.com/jimathy/jim-consumables)

## v1.7.3:
- Attempt to fix modelhides for some people
- Change/Add support for creating new DJBoothes in (https://github.com/jimathy/jim-djbooth)
- Change/Add support for creating jobGarages in (https://github.com/jimathy/jim-jobgarage)
- Removed garage.lua as jim-jobgarage is used instead

## v1.7.2:
- Remove djbooth info from the config to void confusion

## v1.7.1:
- Remove left over testing prints from re-write
- Improved `OX_Lib` Context support (better layout for ingredients)
- Added image icons to ox_lib menus
- Added `OX_Lib` Progressbar suppport
- Add job check for stashes
- Added more options to blip creation
- Improved script stopping/restarting events
- Removed Built-in DJ Boothes, instead use (https://github.com/jimathy/jim-djbooth)

## v1.7:
- **Complete re-write**
- Update install.md
- Included instructions to make use of Jim-Consuambles if wanted
- Multiple MLO/Job support
- Support for `GABZ BAHAMA MAMAS MLO`
- `OX_Inventory` Support
- `OX_Target` Support
- `OX_Lib` Context Menu support
- *Basic* `OX_Lib` notification support (Set `Config.Notify = "ox"`)
- Updated shared functions to give more info and be more optimized

## v1.6.7:
- Workaround for the HasItem allowing crafting when items aren't there

## v1.6.6:
- Made the `HasItem` functions built in, so no edits to core needed
	- This allows optimizations + makes crafting menus open/load much faster
- Add item duping protection to item crafting
- Fix doubled "item removed" box when eating and drinking

## v1.6.5:
- Gabz MLO Dancing Poles now have collision and now have WAY better targetting
- cn.lua added thanks to VossCat
- Item Duping protection added

## v1.6.4:
- Locale support thanks to Dafke

## v1.6.3:
- Fix prop locations and incorrect props spawning for gabz mlo

## v1.6.2:
- Attempt to fix peoples target issues with poles.lua breaking other targets
- Add events to shared function file
	- Now makes more use of the events included

## v1.6.1:
- Fix convector error message

## v1.6:
- New shared file for all the functions
- Optimized how peds and props are made
- Made chair code easier to use
- Built in DJ Booth Fixes

## v1.5.1:
- Hotfix for built in job garage being usable by everyone

## v1.5:
- Added Ped strippers
	- Tip for stress relief
	- Configurable in the config.lua
	- have fun
- Fixed shop targets having a chance of being broken
- Optimisations
	- Tidied up Pole Dancing code
	- Tidied up Chair Code
	- Improved the loading of models
	- General code tidy

## v1.4.2:
- Revert door stuff/model hiding to v1.3 version
- Added a repeating door model hide (incase it magically comes back) to entering building polyzone

## v1.4.1:
- Attempt to replace door removal with the ability USE the door

## v1.4:
- Added Support for CheckMarks
	- This is a toggle in the config, if it causes issues(like lag) disable it
- Added Support for Jim-Shops
- Upgraded Crafting Systems
- Added simple Toy/Prize support, info in the config.lua
- Added support for qb-menu icons
- Improved loading and unloading of qb-targets and props
- Added Job Garage for deliveries
- Change emotes in the install.md that require the contract dlc
- Added built-in custom DJ Booth to the stage
	- Target the closest amp to the drum kit
	- You can enable this easily in the config
	- Requires xSound - https://github.com/Xogy/xsound
- Added support for ps-progressbars

## v1.3:
- Optimization Update
	- Runs at 0.0ms idle and better loops

## v1.2.3:
- Removed while loops from menu's to reduce lag
- Changed item name from install.md being incorrect
	- "mint" was supposed to be "mintleaf"
	- fixes for new food not being usable
- Fixes Beers and Coffees not giving items at the end of progress bars

## v1.2:
- Treat this update as a new install.
- Complete rewrite of the script
	- Now includes dynamic menu and crafting systems
	- Change items and their requirements in the config
	- Think of it as an example of a new framework for my scripts
- Complete redo of the drinks menu
	- 10 New Cocktails
	- 10 New Ingredients
	- 4 New drinks
	- 3 new foods
- Removed most food items as they were a admittedly a lazy duplicate of henhouse
	- Added 3 new food menu items
	- Sliders
	- Tacos
	- Tater-tots
- Optimizations to Pole and Chair code
	- While loops now run at 50 instead of 7
	- Changes idle time from 0.03 to 0.01
- Upped alcohol effects from 8 seconds max to 60 seconds max.

## v1.1:
- Payment systems removed/changed in favour of support for my free payment script jim-payments: https://github.com/jimathy/jim-payments#
	- Add this script to your server and payment systems will work as normal with extra features
	- This change removes events from client.lua and server.lua
- Added item checkmarks to qb-menu's to show if you have the required items or not
	- This adds changes to client.lua
- QoL Fixes
- New items added
	- Added new drinks to fridge and beer tap