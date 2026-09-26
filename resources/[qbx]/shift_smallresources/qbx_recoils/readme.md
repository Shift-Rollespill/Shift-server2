# QBX Recoils

Custom per-shot recoil for the firearms actually used on the server (see
`ox_inventory/data/weapons.lua` for the active weapon list).

- Vertical + horizontal camera kick per shot, detected via ammo-in-clip changes
  (so it scales correctly for both semi-auto and full-auto weapons).
- Recoil climbs the longer you hold the trigger and resets once you stop.
- Camera settles back toward center after the last shot.
- Aiming (ADS) and having a grip/compensator attached reduce the kick.

Tune per-weapon values and the global feel in `config.lua`.

dependency `ox_lib`
