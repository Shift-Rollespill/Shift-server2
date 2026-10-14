# Flytting til den dedikerte serveren (srv14243, 193.200.229.217)

## Rekkefølge
1. **Brannmur** (på den dedikerte, som admin): fyll inn `$AdminIPs` øverst i `brannmur.ps1` og kjør den.
2. **MariaDB 13.0** (dump fra 12.2 på VPS-en kan leses rett inn). Alt ligger på C: – Gigahost-maskinen har én disk. I installeren:
   - Data directory: la standardvalget stå (`C:\Program Files\MariaDB 13.0\data`)
   - Port: **3307** (samme som i dag, så tilkoblingen i server.cfg kan stå)
   - Kryss **av** for UTF8 som standard, **ikke** «Enable access from remote machines for root»
   - Ikke sett `bind-address=127.0.0.1` – HeidiSQL-tilgang utenfra styres av brannmuren via `tilgang.cmd`
   - Lag én felles bruker for HeidiSQL (i `mariadb.exe -u root -p -P 3307`):
     `CREATE USER 'shiftdev'@'%' IDENTIFIED BY '<langt passord>'; GRANT ALL PRIVILEGES ON qbox_24f80a.* TO 'shiftdev'@'%';`
2b. **IP-tilgang**: dobbeltklikk `tilgang.cmd` → nettside på `http://127.0.0.1:47800` (kun på serveren, via RDP)
   der IP-er får tilgang til databasen (3307) og/eller txAdmin (40120/40121). Lista ligger i `%ProgramData%\ShiftTilgang`.
3. **Prøvedump** (på VPS-en, fra repo-roten): `powershell -ExecutionPolicy Bypass -File tools\dedikert\db-eksport.ps1`
   Havner i `Desktop\shift-migrering\`. Kopier `.sql` + `.sha256` over (RDP-utklippstavle eller delt mappe).
4. **Import** (på den dedikerte):
   `powershell -ExecutionPolicy Bypass -File .\db-import.ps1 -DumpFile C:\Shift\migrering\<fil>.sql -AppUser shift`
5. **Test** prod-serveren med noen admins mot prøvedumpen.
6. **Bytte**: stopp FXServer på VPS-en → ny dump → `db-import.ps1 ... -Force` → start på den dedikerte.

## Mappeoppsett
```
C:\Shift\prod      git clone, branch main   port 30120  txAdmin 40120  DB qbox_24f80a
C:\Shift\dev       git clone, branch dev    port 30121  txAdmin 40121  DB qbox_dev
C:\Shift\backup    nattlige dumper
C:\Shift\migrering  dump + ekstra-filer fra VPS-en
```
Dev-databasen fylles med `db-import.ps1 -DumpFile <fil> -Database qbox_dev -Force`.
