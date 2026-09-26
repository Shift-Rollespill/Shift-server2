from pathlib import Path
p=Path('resources/[qbx]/shift_hud/web/src/components/Minimap/main.tsx');s=p.read_text().replace('<Text', '<Text ff="Map Condensed, Barlow Condensed Native, sans-serif"');p.write_text(s)
