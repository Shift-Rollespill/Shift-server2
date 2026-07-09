### Simple Menu by Weave ###

# FEATURES
- You can create menus in your resources
- The menu can be dragged and dropped
- The menu position is saved on the client side

# INSTALLATION

**STEP 1** Add `weave_menu` folder to your resources folder.

**STEP 2** Add this line to your server.cfg file:
```
  ensure weave_menu
```

**STEP 3** Create menus in your resources.

**STEP 4** Start the server.


# HOW TO CREATE A MENU

**STEP 1** Make a variable at the top of your client script. Then use the export function or trigger event to get WMenu object.
Examples:

- Using the event
```
WMenu = nil

TriggerEvent('wmenu:getWMenuObject', function(wmenu)
    WMenu = wmenu
end)
```
- Using the export function
```
WMenu = nil

getWMenuObject(function(wmenu)
	WMenu = wmenu
end)
```
**STEP 2** Create your own menu using `WMenu.OpenMenu` function.
```

WMenu.OpenMenu(name, resource, title, elements, onAction, onClose, onMouseOver, onMouseOut)

```
Example:
```
WMenu.OpenMenu('menu_name', GetCurrentResourceName(), 'Menu Title',
    {
    	{label = "First", yourData = 1},
    	{label = "Second", yourData = 2},
    	{label = "Third", yourData = 3},
    }, function(menu, id)
        menu.close() -- this function closes this menu
        print("click element", menu.elements[id].yourData)
    end, function()
        print("close menu")
    end, function(menu, id)
        print("mouse over element", menu.elements[id].yourData)
    end, function(menu, id)
        print("mouse out of element", menu.elements[id].yourData)
end)  
```

**STEP 3** Use other functions.

Use `WMenu.CloseMenu()` to close the menu that is currently open.
Use `WMenu.CloseAll()` to close all the menus that are currently open.
Use `WMenu.IsOpen(name, resource)` to check if the menu named `name` is opened in the resource named `resource`
