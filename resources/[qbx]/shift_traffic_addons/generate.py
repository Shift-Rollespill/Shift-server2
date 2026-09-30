"""
Regenerates popcycle.dat and popgroups.ymt from base/ + config.json.

base/popcycle.dat and base/popgroups.ymt are pristine (unmodified) copies of GTA's own
population files - they are never edited directly and never read back in as input, so
re-running this script always produces the same result from the same config (no drift).

Usage:
    python generate.py

Then restart the resource in-game for the change to take effect.
"""

import json
import re
from pathlib import Path

ROOT = Path(__file__).parent
config = json.loads((ROOT / "config.json").read_text(encoding="utf-8"))

group_name = config["groupName"]
flags = config.get("flags", "POPGROUP_AMBIENT")
models = config["models"]
default_chance = config.get("customChance", 70)
zone_chances = config.get("zoneChances", {})
exclude_zones = set(config.get("excludeZones", []))
exclusive = config.get("exclusiveCars", True)
van_models = set(config.get("vanModels", []))
car_weight = config.get("carWeight", 1)
van_weight = config.get("vanWeight", 1)
common_models = config.get("commonModels", [])

if not 0 <= default_chance <= 100:
    raise RuntimeError("customChance must be between 0 and 100")

invalid_zone_chances = {zone: chance for zone, chance in zone_chances.items() if not 0 <= chance <= 100}
if invalid_zone_chances:
    raise RuntimeError(f"zoneChances values must be between 0 and 100: {invalid_zone_chances}")

unknown_common = [m for m in common_models if m not in models]
if unknown_common:
    raise RuntimeError(f"commonModels contains model(s) not present in models: {unknown_common}")


def patch_popgroups():
    text = (ROOT / "base" / "popgroups.ymt").read_text(encoding="utf-8")

    # The engine picks roughly uniformly at random from a group's model list, so the only way
    # to bias the odds is to list some models more times than others.
    weighted_models = []
    for model in models:
        weight = van_weight if model in van_models else car_weight
        weighted_models.extend([model] * max(1, weight))

    models_xml = "\n".join(
        f"        <Item>\n          <Name>{model}</Name>\n          <Variations type=\"NULL\"/>\n        </Item>"
        for model in weighted_models
    )
    group_xml = (
        f"    <Item>\n"
        f"      <Name>{group_name}</Name>\n"
        f"      <models>\n{models_xml}\n      </models>\n"
        f"      <flags>{flags}</flags>\n"
        f"    </Item>\n"
    )

    marker = "  </vehGroups>"
    if marker not in text:
        raise RuntimeError("Could not find </vehGroups> in base/popgroups.ymt - file format may have changed")

    text = text.replace(marker, group_xml + marker, 1)
    (ROOT / "popgroups.ymt").write_text(text, encoding="utf-8")
    print(f"popgroups.ymt: added group {group_name} with {len(models)} distinct model(s), {len(weighted_models)} weighted entries (cars x{car_weight}, vans x{van_weight})")


ZONE_NAME_RE = re.compile(r"^[A-Za-z][A-Za-z0-9_]*$")
CARS_MARKER = " cars "


def scale_groups_to_total(tokens, target_total):
    """Scale GTA vehicle-group weights to target_total using largest remainders."""
    groups = [(tokens[i], int(tokens[i + 1])) for i in range(0, len(tokens), 2)]
    current_total = sum(weight for _, weight in groups)
    if current_total == 0:
        return [(name, 0) for name, _ in groups]

    exact = [(name, weight * target_total / current_total) for name, weight in groups]
    scaled = [[name, int(value), value - int(value)] for name, value in exact]
    remaining = target_total - sum(item[1] for item in scaled)
    for item in sorted(scaled, key=lambda value: value[2], reverse=True)[:remaining]:
        item[1] += 1
    return [(name, weight) for name, weight, _ in scaled]


def patch_popcycle():
    lines = (ROOT / "base" / "popcycle.dat").read_text(encoding="utf-8").splitlines()

    out = []
    current_zone = None
    expect_zone_name = False
    patched_zones = set()

    for line in lines:
        stripped = line.strip()

        if stripped == "POP_SCHEDULE:":
            expect_zone_name = True
            out.append(line)
            continue

        if expect_zone_name:
            current_zone = stripped
            expect_zone_name = False
            out.append(line)
            continue

        if stripped == "END_POP_SCHEDULE":
            current_zone = None
            out.append(line)
            continue

        cars_idx = line.find(CARS_MARKER)
        if current_zone and current_zone not in exclude_zones and cars_idx != -1 and stripped and not stripped.startswith("//"):
            insert_at = cars_idx + len(CARS_MARKER)
            chance = zone_chances.get(current_zone, default_chance)

            if exclusive:
                # Drop every other group from this row's cars list entirely - only our own
                # models are left as candidates, so nothing else can be picked here.
                line = line[:insert_at] + f"{group_name} 100"
            else:
                # Make the configured chance an actual percentage: our group receives `chance`
                # points and all original GTA groups share the remaining points proportionally.
                tokens = line[insert_at:].split()
                if len(tokens) % 2:
                    raise RuntimeError(f"Unexpected cars list in zone {current_zone}: {line}")
                gta_groups = scale_groups_to_total(tokens, 100 - chance)
                gta_text = "  ".join(f"{name} {weight:02d}" for name, weight in gta_groups)
                line = line[:insert_at] + f"{group_name} {chance:02d}  {gta_text}"
            patched_zones.add(current_zone)

        out.append(line)

    (ROOT / "popcycle.dat").write_text("\n".join(out) + "\n", encoding="utf-8")
    mode = "as the ONLY group (all other vehicle groups removed)" if exclusive else f"at {default_chance}% by default, with GTA groups sharing the remainder"
    print(f"popcycle.dat: added {group_name} to {len(patched_zones)} zone(s), {mode}")


def patch_client():
    client_path = ROOT / "client.lua"

    if not common_models:
        if client_path.exists():
            client_path.unlink()
            print("client.lua: removed (commonModels is empty)")
        return

    # GTA's population system leans towards models already resident in memory and tends to skip
    # ones that would need a fresh stream request for a throwaway ambient spawn. Only this small
    # curated subset gets force-loaded and kept resident - NOT all of `models` - to keep the
    # performance cost low while still fixing "my everyday cars barely show up".
    model_list = "\n".join(f"    `{model}`," for model in common_models)
    content = f"""-- Auto-generated by generate.py from config.json (commonModels) - do not edit directly

local models = {{
{model_list}
}}

CreateThread(function()
    for i = 1, #models do
        RequestModel(models[i])
    end

    local deadline = GetGameTimer() + 15000
    local pending = true
    while pending and GetGameTimer() < deadline do
        pending = false
        for i = 1, #models do
            if not HasModelLoaded(models[i]) then
                pending = true
                break
            end
        end
        if pending then Wait(250) end
    end
    -- Intentionally never call SetModelAsNoLongerNeeded: these stay resident for the session
    -- so the population system always has them ready instead of skipping them.
end)
"""
    client_path.write_text(content, encoding="utf-8")
    print(f"client.lua: generated warm-up script for {len(common_models)} common model(s)")


patch_popgroups()
patch_popcycle()
patch_client()
print("Done. Restart the resource in-game to apply.")
