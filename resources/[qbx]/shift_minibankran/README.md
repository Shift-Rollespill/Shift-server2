# shift_minibankran

Minibankran i NoPixel-stil. Brekk opp frontpanelet med et ring-minigame, panelet
løsner og faller på fortauet, sedlene sprøytes ut av utmatingssluket og kan
plukkes opp fra bakken.

Bygget som en pikselnær kopi av klippet
[The City's first ATM robbery | GTA NoPixel V](https://www.youtube.com/watch?v=EdvPRnxy6sE).
Alle mål og farger i `web/` er målt bilde-for-bilde fra det klippet, ikke
gjettet — se kommentarene i `web/progress.html` og `web/keyhint.html`.

## Flyt

1. Sikt på en minibank → `[E] PRY OPEN` (ox_target)
2. Trykk E → pry-animasjon starter, ring-widgeten dukker opp på bakken foran
   minibanken, og tastehintet nederst til høyre viser `[E] TAP / [ESC] CLOSE`
3. Spam E → den hvite buen fyller seg med klokka fra kl. 12. Hver fullførte
   sveip fyller én av tre cyan streker. ~7 s per trinn, ~21 s totalt
4. Etter tredje trinn: panelet løsner, sedlene sprøytes ut
5. `[E] PICKUP` på sedelhaugene → `Rullede sedler` i inventaret

`[ESC]` avbryter. Fullførte trinn beholdes, det påbegynte trinnet mistes.

## Endringer etter test (sammenlignet med klippet bilde for bilde)

- **Ringen var usynlig.** `visible=true` ble bare sendt én gang, før DUI-siden
  var lastet. Nå sendes hele tilstanden jevnlig, og DUI-en lages ved oppstart.
- **Pryingen ble avbrutt midt i.** Rask tapping fullførte et trinn på ~2 s,
  serveren avviste alt under 3,5 s og pryingen stoppet. Ringen fylles nå aldri
  raskere enn 65 % av `stageSeconds`.
- **Pryingen frøs ox_target.** `startPry` kjører nå i egen tråd.
- **Panel og sedler havnet under bakken / inne i veggen.** Faste offsets er
  byttet ut med posisjoner regnet fra modellens faktiske mål, og fronten er
  siden raneren står på (sendes via serveren så alle ser det samme).
- **Panelet** vipper nå ut og legger seg flatt på fortauet, som i klippet.
- **Sedlene** skytes rett opp i en søyle i ~5 s og blir liggende løst og
  spredt (ikke i tette hauger). PICKUP-sonen legges der sedlene faktisk landet.
- **Animasjonen** var en knestående vaskeanimasjon. Nå står man oppreist
  mot minibanken, med fallback hvis dict-en ikke finnes.
- Ugyldige modeller/animasjoner krasjer ikke lenger hele flyten (pcall).
- Spillere som kommer til etterpå ser åpne minibanker uten å spille søylen på nytt.

### Panelet og det åpne hullet (client/visual.lua)

Basespillet har ingen modell for en minibankfront eller en "åpnet"
minibank, så begge tegnes i koden med DrawPoly:

- **Hullet**: fronten blir mørk og tom med kant og tomme kassetthyller.
- **Panelet**: samme størrelse som fronten, hengsles i underkanten, vipper
  forover og legger seg med den mørke baksiden opp (med ribber), som i klippet.

Treffer ikke hullet fronten på en modell: sett `Config.debug = true`, stå
foran minibanken og skriv `/mbface`, og juster `Config.atmFace` for den modellen.

## Avhengigheter

`ox_lib`, `ox_target`, `ox_inventory`. `ps-dispatch` er valgfritt (politivarsel).

## Hva som ble lagt til utenfor denne mappen

| Fil | Endring |
| --- | --- |
| `[ox]/ox_inventory/data/items.lua` | `rolled_cash` ("Rullede sedler") |
| `[ps]/ps-dispatch/client/alerts.lua` | `AtmRobbery(opened)`-export |
| `[ps]/ps-dispatch/shared/config.lua` | `atmrobbery`-blip |
| `[ps]/ps-dispatch/locales/{no,en}.json` | `atmtamper` (`atmrobbery` fantes alt) |

## Teknikk

Ring-widgeten og tastehintet er to forskjellige ting:

- **Ringen** er en DUI-tekstur (`web/progress.html`) tegnet med
  `SetDrawOrigin` + `DrawSprite`, låst til et verdenspunkt. Det er grunnen til
  at ringen er en perfekt sirkel og ikke en ellipse — den er en skjermflate i
  verden, ikke en dekal som ligger flatt på bakken. Samme teknikk som
  `ox_target/web/v2` bruker på sine prompts.
- **Tastehintet** er vanlig NUI (`ui_page`), fast nederst til høyre.

`[E] PRY OPEN` og `[E] PICKUP` kommer rett fra ox_target v2, som allerede
rendrer keycap + Barlow Condensed-label verdenslåst.

Sedlene og panelet er **lokale** props, ikke nettverksobjekter. Serveren sender
bare en seed, og hver klient regner ut samme spredning fra den. Det gir
identisk bilde hos alle uten å legge 100+ nettverksobjekter på serveren.

Serveren eier all progresjon: trinn må komme i rekkefølge, ett om gangen, ikke
raskere enn halve den konfigurerte tiden per trinn, og spilleren må stå inntil
minibanken. En haug kan ikke plukkes to ganger.

## Målte verdier fra klippet

| | Klippet (1920×1080) | Forhold |
| --- | --- | --- |
| Ring, ytre diameter | 90 px | — |
| Buens tykkelse | 12 px | 0.1333 D |
| Mørk skive, radius | 45 px | = buens ytterkant |
| Keycap | 21 px | 0.2333 D |
| Strek | 24 × 6 px | 0.2667 × 0.0667 D |
| Mellomrom mellom streker | 6 px | 0.0667 D |
| Strekrad, senter | — | 1.211 × radius under ringsenteret |
| Cyan (fylt strek) | `rgb(58, 250, 242)` | — |
| Mørk skive | `#2c2c2c` @ alfa 0.92 | — |
| Tom strek | `rgb(41, 43, 43)` | — |
| Trinn | 3 | — |
| Tid per trinn | ~7,0 s | — |
| Tastehint-panel | `rgba(16,18,26,0.78)`, 45 px fra høyre, 41 px fra bunnen | — |

Widgeten har identisk størrelse på skjermen uansett avstand (målt til samme
90 px bbox ved t=41, t=46 og t=79), derfor tegnes spriten i faste piksler.

## To ting som fortsatt mangler riktig prop

To av dem er PLASSHOLDERE i `shared/config.lua` og merket der. Sedlene er
funnet (se under):

1. **`Config.props.panel`** — frontpanelet. NoPixel bruker en custom modell;
   `prop_elecbox_16` står inntil en egen finnes.
2. **`Config.props.openModel`** — en "utgravd" minibank. `nil` beholder
   originalen, så selve minibanken ser lukket ut når den er åpnet.

Sett `Config.debug = true` for å prøve kandidater in-game:

```
/mbprop <modellnavn>   spawner modellen foran deg
/mbpropclear           rydder dem
/mbwidget              viser ring-widgeten på nærmeste minibank
/mbinfo                skriver nøkkel, modell og heading for nærmeste minibank
```

## Sedlene (funnet via forge.plebmasters.de)

| Config | Prop | Hvorfor |
| --- | --- | --- |
| `props.note` | `prop_cash_note_01` | Flat 100-dollarseddel. Enkeltsedlene som sprutes ut av sluket. |
| `props.pile` | `bkr_cash_scatter_02` | Løse 100-dollarsedler som overlapper i en tett haug — praktisk talt identisk med haugen i klippet. Étt prop per haug i stedet for tjue. |

Begge er basegame/mpbiker, så ingenting må streames.

Avvist underveis: `bkr_cash_scatter_20a`/`_100a` og `bkr_prop_bkr_cash_scatter_01`/`_03`
er *bunter* lagt ut i rutenett (falskmyntner-oppsett), ikke løse sedler.
`hei_obankb_atm1`/`atm2` er feilmerket i datasettet — de er tregjerder, ikke
minibanker.

Minibankene i klippet er veggmonterte og blåe, altså `prop_atm_02` /
`prop_atm_03`. `prop_atm_01` er den frittstående varianten med skjrm på
toppen. Alle fire står i `Config.atmModels` siden de alle kan ranes.

## Tuning

Alt ligger i `shared/config.lua`. De vanligste:

- `Config.minigame.mode` — `'tap'` (spam E, som i klippet) eller `'hold'`
  (ringen fyller seg av seg selv)
- `Config.minigame.stages` / `stageSeconds` — 3 og 7.0 matcher klippet
- `Config.minigame.tapGain` — `stageSeconds / tapGain` gir antall trykk per
  trinn (7.0 / 0.055 ≈ 18)
- `Config.loot` — hvor mye `rolled_cash`, og hvor mange hauger det deles i
- `Config.cooldown` — per minibank, per spiller, globalt
- `Config.police.required` — minste antall politi på vakt
- `Config.widget.forward` / `.right` — hvor ringen står. `/mbwidget` for å se

Tekstene `PRY OPEN`, `PICKUP`, `TAP`, `CLOSE` og `STOP PRYING` står på engelsk
i **begge** locale-filene, fordi det er de ordene klippet viser. Feilmeldinger
og varsler er norske i `locales/no.json`. Bytt prompt-ordene der hvis du heller
vil ha dem på norsk.
