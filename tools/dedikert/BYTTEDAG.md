# Byttedag: VPS → dedikert (srv14243, 193.200.229.217)

Må skje **før 26.10.2026**: da utløper prøvelisensen til Windows på VPS-en.
Regn med 1–2 timer nedetid. Kryss av underveis.

## Dagen før
- [ ] Varsle spillerne i Discord: tidspunkt for nedetid og ny IP **193.200.229.217**
      (bruker dere cfx.re/join-lenken, følger den license keyen og trenger ingen endring).
- [ ] Ha prod license keyen klar. Den skal ligge i `C:\Shift\prod\instans.cfg` på byttedagen.
      Tester dere på den dedikerte før byttet, bruk en test-/dev-key i mellomtiden.
- [ ] Få WaveShield-panelet klart til å bytte server-IP til 193.200.229.217.
- [ ] Sjekk om luxu_admin-panelet (ExternalWebPanel) har IP-hviteliste, og legg til 193.200.229.217.

## 1. På VPS-en: få med alt
- [ ] **Git:** `git status` i serverrepoet. Commit og push alt som er endret direkte på VPS-en,
      ellers blir det borte.
      **IKKE** kjør `git pull` på VPS-en (de lokale committene på den dedikerte fjerner nøklene fra `server.cfg`).
- [ ] **Stopp serveren i txAdmin** (stopp server, ikke bare restart). Ingen spillere skal være inne.
- [ ] Dump databasen (fra repo-roten):
      `powershell -ExecutionPolicy Bypass -File tools\dedikert\db-eksport.ps1`
      → `Desktop\shift-migrering\qbox_24f80a_<dato>.sql` + `.sha256`
- [ ] Samle ekstra-filene:
      `powershell -ExecutionPolicy Bypass -File tools\dedikert\samle-filer.ps1`
      → `Desktop\shift-migrering\ekstra-filer_<dato>.zip`
- [ ] Kopier `.sql`, `.sha256` og `.zip` til `C:\Shift\migrering` på den dedikerte.
- [ ] La VPS-en stå **stoppet**, men ikke slått av. Den er reserveplanen.

## 2. På den dedikerte: les inn
- [ ] Stopp serveren i txAdmin her også, hvis den kjører.
- [ ] **Git:** Forkast først det testserveren har skrevet i filer som ligger i git
      (`git -C C:\Shift\prod status`, typisk `shift_streamdebug/incidents.json` og `luxu_admin/logs/heatmap.json`):
      `git -C C:\Shift\prod checkout -- "resources/[standalone]/shift_streamdebug/incidents.json" resources/luxu_admin/logs/heatmap.json`
- [ ] `git -C C:\Shift\prod pull --rebase` for å få med det som ble pushet fra VPS-en.
      Løs eventuelle konflikter i `server.cfg`. Hemmeligheter skal **ikke** tilbake i `server.cfg`, bare i `instans.cfg`.
- [ ] Les inn databasen (PowerShell som administrator, spør om root-passordet):
      `powershell -ExecutionPolicy Bypass -File C:\Shift\prod\tools\dedikert\db-import.ps1 -DumpFile C:\Shift\migrering\<fil>.sql -Force`
      **Ikke** bruk `-AppUser`: brukeren `shift` finnes allerede, og `-AppUser` gir den nytt passord.
      Sjekk at det står `SHA256 OK` og at alle tabellene ble lest inn.
- [ ] Pakk ut ekstra-filene til en tom mappe, for eksempel `C:\Shift\migrering\ekstra`, og kopier:
  - [ ] `Shift-server2\*` oppå `C:\Shift\prod`. Det gjelder git-ignorerte filer som `db\`, web-builds og nøkler.
  - [ ] Fra `txData\default\data\`: `playersDB.json` (spillere, bans, advarsler) til `C:\Shift\txData\default\data\`.
        **Ikke** kopier `config.json`, for den har feil `dataPath` for denne maskinen.
  - [ ] `txData\admins.json` til `C:\Shift\txData\` (bare hvis noen admins er endret siden 14.10).
  - [ ] **Ikke** `claude-minne\`. Minnet på den dedikerte er nyere.
- [ ] Sjekk `C:\Shift\prod\instans.cfg`: **prod license key**, `mysql_connection_string` til `shift@localhost:3307/qbox_24f80a`.
- [ ] Oppdater server-IP-en til 193.200.229.217 i WaveShield-panelet og eventuell IP-hviteliste i luxu_admin-panelet.

## 3. Start og test
- [ ] Kjør `C:\Shift\start-prod.bat` og logg inn i txAdmin (http://193.200.229.217:40120).
- [ ] Les `C:\Shift\txData\default\logs\fxserver.log`: ingen `Native Crash Reporting`,
      ingen `Couldn't start resource`, oxmysql kobler til, WaveShield «successfully loaded».
- [ ] Bli med i spillet: karaktervalg, penger/bank, inventar, kjøretøy i garasje, telefon (lb-phone),
      politi/helse-jobb, dører (ox_doorlock), voice/radio.
- [ ] Sjekk at serveren står i serverlista som «Shift Rollespill».
- [ ] Åpne for spillerne og si fra i Discord.

## 4. Etterpå
- [ ] Push de lokale committene: `git -C C:\Shift\prod push`.
- [ ] Ta en manuell dump på den dedikerte med `db-eksport.ps1` til nattlig backup er satt opp.
- [ ] Slett krasjdumpene fra 37346: `Remove-Item C:\Shift\FXServer-37346\crashes\*.dmp` (ca. 88 GB).
- [ ] Etter noen dager uten problemer: **Slå av** VPS-en i Gigahost. **Ikke slett** før alt er bekreftet.
- [ ] Bytt nøklene som har ligget i git-historikken: license key, luxu_admin, Fivemerr, Pexels, Steam, webhooks.

## Reserveplan
Går noe galt **før spillerne har spilt på den dedikerte**: stopp den dedikerte og start VPS-en i txAdmin igjen.
Ingen data er tapt, for VPS-en har fortsatt databasen sin.
Har spillerne allerede spilt på den dedikerte, er det dataene der som gjelder. Da fikser vi heller feilen der.
