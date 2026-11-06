KVADRATISK KARTSCENE + RUND RAMME (GPS-linja gar helt ut til kartkanten, ingenting synlig utenfor)

Hvorfor: GTA klipper rutelinja mot et firkantet rektangel. Med kvadratisk kartscene tangerer
rektanglet sirkelen, sa linja gar helt ut til kanten. De fire hjornene utenfor sirkelen dekkes av
en rund mork ramme (cornerCover) som NUI tegner oppa spillbildet.

1. Ta backup av shift_kart/stream/minimap.gfx, og erstatt den med minimap.gfx i denne mappa.
2. Erstatt shift_hud/stream/circlemap.ytd med circlemap.ytd i denne mappa.
3. I configs/config.lua:
     minimap = { zoom = 1100, ... }
     mapClip = {
         circleRect = true,
         circleWidth = 1.0,
         clipScale = 1.0,
         squareStage = true,
         cornerCover = true,
         zoomScale = 1.0,
         iconScale = 1.0,
         mask1g = true,
         blipRadius = 0,
     }
4. Restart shift_kart og shift_hud (helst hele spillet). Kjor /kartlab nullstill en gang.

Gar noe galt: legg tilbake de gamle filene og sett squareStage = false, cornerCover = false,
circleWidth = 1.4, clipScale = 0.58, zoomScale = 0.62, iconScale = 1.6, zoom = 850.
