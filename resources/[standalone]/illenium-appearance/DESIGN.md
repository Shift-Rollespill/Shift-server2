# DESIGN.md – Karakterskaper (illenium-appearance)

Formatet følger Stitch DESIGN.md-oppsettet slik det brukes i
[awesome-design-md](https://github.com/voltagent/awesome-design-md).

Figma-fil: https://www.figma.com/design/DgsPnJAG5xk2JUsTT7mz5D
Gjeldende design er rammene merket **«v5»**, pluss «Antrekk», «Lagre» og
«Venter». Rammer merket v1–v4 og «1 · … 6 ·» uten v5 er eldre utkast og skal
ikke bygges.

| Skjerm | Figma-node |
| --- | --- |
| v5 · 1 · Ansikt og kropp | `59:2` |
| v5 · 2 · Ansiktsjusteringer | `59:207` |
| v5 · 3 · Detaljer | `59:330` |
| v5 · 4 · Hår | `59:537` |
| v5 · 5 · Klær | `59:691` |
| v5 · 6 · Tatoveringer | `59:918` |
| De samme på hvit bakgrunn (viser uttoningen) | `59:1049` … `59:1960` |
| Antrekk · lagrede (mørk / hvit) | `64:2` / `64:74` |
| Lagre · steg 1, 2, 3 | `64:145`, `64:154`, `64:163` |
| Venter · lukking / åpning | `64:187` / `75:2` |

## 1. Visuelt tema og stemning

En blanding av den nyere GTA-menystilen (kursive versaler, hvite
tittelstriper, mørke rader med hvit kantlinje, taster med «/» mellom) og et
eget preg: menyen står til venstre, bakgrunnen er en uttoning i stedet for en
boks, og cyan brukes sparsomt. Karakteren er forhåndsvisningen. Mørkt, flatt,
minimalistisk. Bakgrunnen og figuren i Figma er plassholdere for spillkameraet
og skal ikke bygges.

## 2. Farger og roller

| Navn | Verdi | Rolle |
| --- | --- | --- |
| Boks | `#090C11` 94 % | Rader, felt, faner, tastestripe |
| Hvit | `#FFFFFF` | Markert rad, aktiv fane, tittelstriper, «Bekreft», tekst |
| Svart | `#000000` | Tekst og ikoner på hvitt, pilknapper på markert rad |
| Cyan | `#00B4D8` | Kantlinje på markert rad, sliderfyll, pris, ventesirkel |
| Grå | `#B4BBC6` | Underskrift, sekundær tekst |
| Pilknapp | hvit 14 % | Pilknapper på vanlige rader |
| Uttoning venstre | svart 0 → 35 → 72 → 88 % | 900 px bred, fra gjennomsiktig (høyre) til nesten svart (venstre kant) |
| Uttoning bunn | svart 0 → 45 → 80 → 92 % | 520 px høy, bak antrekksrekken |

Fargeruter for hår, sminke og klær er innhold, ikke del av paletten.

## 3. Typografi

Barlow Condensed overalt. Alt i versaler og **Bold Italic**, unntatt verdier
og tellere (SemiBold Italic) og forklarende setninger (Medium, vanlig
setningsform).

| Rolle | Størrelse |
| --- | --- |
| Overskrift i meny («KLÆR») | 32 |
| Underskrift etter «/» | 17, grå |
| Radetikett, faner | 20 |
| Verdi («12 / 87») | 18 |
| Tittelstripe | 15, svart |
| Tastestripe | 16 (tast 14) |
| «Bekreft» | 24 |
| Dialogtittel («Lagre karakteren?») | 44 |

## 4. Komponenter

Radius 0 overalt. Ingen skygger. Ingen kantlinjer rundt bokser.

- **Fanelinje** (øverst til høyre, 48/40 px fra kant): `Q`-tast, faner,
  `E`-tast. Høyde 44, 10 px mellomrom. Aktiv fane hvit med svart tekst.
- **Meny** (venstre): 440 px bred, 48 px fra venstre kant, 40 px fra topp og bunn.
  Ingen egen bakgrunn – den ligger på uttoningen.
- **Overskrift**: hvit tilbakeknapp 36 × 36 med svart pil, så
  `OVERSKRIFT / UNDERSKRIFT`.
- **Underkategorier**: rad av ikonknapper (høyde 46, 3 px mellomrom) rett
  under overskriften. Aktiv er hvit med svart ikon.
- **Rad**: høyde 54, 3 px mellomrom. 2 px hvit kantlinje til venstre, ikon
  22 px, etikett, så velger. Markert rad: hvit med svart tekst og 5 px cyan
  kantlinje.
- **Velger**: pilknapp 36 × 36 – verdi (80 px, midtstilt) – pilknapp. Pilene
  er klikkbare på alle rader, ikke bare den markerte.
- **Tittelstripe**: hvit, høyde 28, svart tekst, teller til høyre.
- **Fargevalg** (samme system for hår, sminke og klær): tittelstripe med
  teller, så kvadratiske fargeruter (alltid 10 per rad, 4 px mellomrom, like
  store i alle fargevalg) i et mørkt felt. Valgt farge har 2 px hvit ramme med
  mørk innerkant; nummerruter blir hvite med svart tall.
- **Slider**: tittelstripe, så felt (høyde 58) med ord i hver ende
  («LAV» – «HØY»), 6 px spor (hvit 18 %), cyan fyll, rund hvit knott 18 px.
- **A–B-slider**: som slider, med «A» og «B» i endene og hvit prosentboble
  over knotten.
- **Hoderute**: mørk rute med hodebilde og nummer, tre i bredden. Valgt har
  2 px hvit ramme. Foreldrekort er to brede ruter med «FORELDER A/B».
- **Avkrysningsrad**: som rad, med 26 px hake til høyre.
- **Bunn**: prisfelt (grå «TOTALPRIS», cyan beløp) og hvit «BEKREFT»-knapp,
  høyde 60.
- **Tastestripe** (nederst til høyre): mørk boks, høyde 40,
  `[TAST] TEKST / [TAST] TEKST / …`. Tastene er hvite med svart tekst.
- **Ikoner**: SVG-strekikoner, 24 × 24, 2 px strek, runde ender. Ligger i
  Figma-filen og kan eksporteres derfra.

### Bilder

- **Ingen bilder av klær.** Plagg velges med nummer og piler, karakteren er
  forhåndsvisningen.
- **Bilder kun av GTA-hoder** (foreldreansikter og lignende ruter). I Figma er
  disse en silhuett med nummer som plassholder.

### Hvilke kategorier som vises hvor

Det er sju kategorier, i denne rekkefølgen: Ansikt og kropp,
Ansiktsjusteringer, Detaljer, Hår, Klær, **Annet**, Tatoveringer.

**Annet** er en egen kategori for det som ikke er klær: briller, ørepynt,
tilbehør, klokke, armbånd, vesker og merker. Disse radene skal ikke ligge i Klær. Annet bruker
nøyaktig samme rader, pilknapper og fargevalg som Klær (ikke tegnet som egen
ramme i Figma – bygg den som Klær, node `59:691`, med disse sju radene).
Alt annet (hodeplagg, maske, overdel, undertrøye, armer, vest, bukser, sko)
blir i Klær.

| Åpnet fra | Kategorier som vises |
| --- | --- |
| Ny karakter (karakterskaper) | Alle sju |
| Pedmeny | Alle sju |
| Klesbutikk, garderobe i bolig, jobbgarderobe | Klær og Annet |
| Frisør | Hår og Detaljer |
| Tatoveringssjappe | Kun Tatoveringer |

- Kategorier som ikke hører til stedet skjules helt – ikke grået ut eller låst.
- Er det bare én kategori, skjules Q/E-tastene og menyen åpner rett på den.
- Andre steder (f.eks. plastisk kirurg) følger samme regel.

### Åpne-hint (ute i spillet)

Figma `88:2`. Vises når spilleren står ved et sted som åpner systemet.

- Samme oppbygging som tastestripen: mørk boks `#090C11` 94 %, høyde 48,
  hvite taster (26 px) med svart tekst, tekst 19 Bold Italic, «/» mellom
  valgene.
- **Plassering: nederst til høyre**, 48 px fra høyre kant og 48 px fra bunnen.
  Boksen vokser mot venstre.

| Sted | Hint |
| --- | --- |
| Jobbgarderobe (på vakt, eller i uniform) | `E` JOBBUNIFORMER (ferdige uniformer fra shared/jobuniforms.lua, etter jobb og grad; uniformen lagres som vanlige klær og er på til man tar på noe annet) / `G` ANTREKK (egne lagrede antrekk) |
| Klesbutikk | `E` ÅPNE KLESBUTIKK / `G` ANTREKK |
| Garderobe i bolig | `E` ÅPNE GARDEROBE / `G` ANTREKK |
| Frisør | `E` ÅPNE FRISØR / `G` FRISYRER (lagrede frisyrer: hår og skjegg) |
| Tatovør | `E` ÅPNE TATOVØR |
| Plastisk kirurg | `E` ÅPNE PLASTISK KIRURG |

### Jobbantrekk

- **To typer garderober**, begge satt opp i illenium-appearance sin config:
  - *Jobbgarderobe*: låst til én jobb, og kan bare brukes når spilleren er på
    vakt. Har «Tilpass jobbantrekk» og «Bytt til …».
  - *Vanlig garderobe* (bolig, leilighet o.l.): ikke låst til jobb. Har «Åpne
    garderobe» og «Antrekk».
- **Ingen faste uniformer.** Jobbantrekket er klærne spilleren selv tar på og
  lagrer med «Tilpass jobbantrekk». Har han ikke lagret noe ennå, gjør «Bytt
  til jobbklær» ingenting og viser «Lag et jobbantrekk først».
- «Tilpass jobbantrekk» åpner samme meny som klesbutikken (Klær og Annet).
- Har spilleren jobbklær på, åpnes ikke klesbutikk, garderobe i bolig,
  pedmeny eller lagrede antrekk. De viser «Bytt til sivile klær først».
  Slik kan jobbklær aldri bli lagret som karakterens vanlige klær.
- Når spilleren lagrer, lagres klærne som **jobbantrekket til den karakteren
  for den jobben** – ikke som karakterens vanlige klær og ikke som et lagret
  antrekk.
- Før menyen åpnes, eller før spilleren bytter til jobbklær, huskes klærne
  spilleren hadde på seg (sivile klær).
- «Bytt til sivile klær» setter tilbake nøyaktig de klærne spilleren hadde på
  før jobbantrekket. «Bytt til jobbklær» tar på det lagrede jobbantrekket.
- Avbryter spilleren tilpassingen, endres ingenting: verken jobbantrekket
  eller de sivile klærne.
- **Selve byttet** («Bytt til sivile klær» / «Bytt til jobbklær») skjer med en
  animasjon der karakteren skifter klær, og en progressbar fra ox_lib vises
  mens det pågår. Klærne byttes først når progressbaren er ferdig. Avbrytes
  den, beholder spilleren klærne han hadde på.

### Lagrede antrekk

- Åpnes som egen meny. Bare en rekke bokser nederst på skjermen, over en
  uttoning som stiger opp nedenfra.
- Rekken er alltid midtstilt og vokser ut fra midten.
- Maks 8 plasser. Overskrift: `ANTREKK / 5 AV 8 PLASSER`.
- Boks: 176 × 92, 4 px mellomrom, ikon, plassnummer og navn. Valgt boks er
  hvit med 4 px cyan strek øverst.
- Siste boks «LAGRE ANTREKK» (stiplet kant, plusstegn) er det **eneste**
  stedet man lagrer et antrekk. Den skjules når alle plassene er fulle.
- Tastestripe: Enter bruk / R gi nytt navn / C del kode / V legg inn kode /
  Del slett / Esc tilbake.
- **Del kode** (Figma `82:62`): samme bånd som lagre-bekreftelsen (330 px),
  «DEL ANTREKK», koden i et felt med hvit kant, knappene «KOPIER» og «LUKK».
  Gjelder antrekket som er valgt.
- **Legg inn kode** (Figma `82:88`): samme bånd, «LEGG INN KODE», skrivefelt
  med cyan markør, knappene «LEGG INN» og «AVBRYT». Antrekket lagres på en
  ledig plass. Er alle plassene fulle, eller koden er ugyldig, vises en kort
  feilmelding i båndet og ingenting lagres.
- Deling og import skjer bare her. Det finnes ingen egen kommando eller gammel
  meny for antrekk.

### Lagre-bekreftelse (når man er ferdig med karakteren)

1. To hvite 3 px linjer kommer inn fra venstre og høyre kant (ca. 0,25 s).
2. De møtes på midten og blir et smalt mørkt bånd.
3. Båndet åpner seg til 260 px (ca. 0,2 s), så kommer «LAGRE KARAKTEREN?»,
   en forklarende linje og to knapper: «LAGRE» (hvit, Enter) og «AVBRYT»
   (mørk med hvit kant, Esc).

«Lagre» lagrer den nye versjonen av karakteren, ikke et antrekk. «Avbryt» går
tilbake til redigeringen.

### Ventevisning

- Samme bånd (150 px), tekst midtstilt over en 64 px sirkel med cyan bue.
- Lukking: «LAGRER KARAKTER». Åpning: «LASTER KARAKTER».
- Vises bare når det tar lengre tid enn normalt: først etter 0,6 s venting.
- Sirkelen snurrer, uten prosent. Den forsvinner når systemet er ferdig.
- Henger det i mer enn 10 s: vis kort feilmelding og slipp spilleren tilbake.

## 5. Layout

Tegnet for 1920 × 1080. Avstander: 3 px mellom rader, 14 px mellom
overskrift, innhold og bunn. Innholdet i menyen ruller, overskrift og bunn
står fast.

## 6. Dybde

Ingen skygger. Dybde kommer fra uttoningen bak menyen og kontrasten mellom
mørke bokser og hvite, markerte flater.

## 7. Gjør og ikke gjør

- Gjør: hvit for det som er valgt, cyan bare som detalj.
- Gjør: vis alltid «nåværende / antall» i velgeren.
- Gjør: bruk fargevalg-komponenten overalt der noe har farge.
- Ikke: bilder av klær.
- Ikke: hel svart bakgrunnsboks bak menyen, eller skillelinje mot spillet.
- Ikke: kameraknapper i menyen – kameraet styres av scriptet som før.
- Ikke: nummer foran overskriften (01, 02 …).

## 8. Skalering

Menyen har fast bredde og skaleres med oppløsningen (1,0 ved 1080p, 1,33 ved
1440p). Må fungere på 16:9 og ultrabred; menyen er festet til venstre kant,
fanelinje og tastestripe til høyre.

## 9. Hurtigreferanse for agenter

«Meny 440 px til venstre på en svart uttoning fra venstre kant. Bokser `#090C11`
94 %, radius 0. Markert = hvit med svart tekst og cyan `#00B4D8` kantlinje.
Barlow Condensed Bold Italic, versaler. Rader 54 px med klikkbare pilknapper
og `n / maks`. Hvite tittelstriper. Ingen bilder av klær, kun av hoder.»
