from pathlib import Path
p=Path('resources/[qbx]/shift_hud/web/src/components/Minimap/main.tsx');s=p.read_text();s=s.replace("fontFamily: \"'Barlow Condensed Native', sans-serif\",", "fontFamily: \"'Map Condensed', 'Barlow Condensed Native', sans-serif\",")
s=s.replace("textShadow: '0.1vh 0.1vh 0.3vh rgba(0,0,0,0.9)',", "textShadow: label === 'N' ? 'none' : '0 1px 3px #000',")
s=s.replace("padding: label === 'N' ? '0 0.15vw' : undefined,", "padding: label === 'N' ? '0 0.15vw' : undefined,\n                  fontFamily: \"'Barlow Condensed Native', sans-serif\",")
s=s.replace("left: '-5.1vw',", "right: 'calc(100% - 0.5vw)',\n                whiteSpace: 'nowrap',")
s=s.replace("height: '0.9vw',", "height: '0.45vw',")
s=s.replace('''          {/* Rotating compass ring — letters + intercardinal ticks. The map
              box itself is now a true square (see targetHeight in
              UpdateMinimapPosition, client/utils.lua), so this can just
              match the wrapper (inset:0) like the border, instead of being
              a separately-sized/centered circle. */}''','''          {/* Compass and all labels inherit the shared map transform. */}''')
p.write_text(s)
p=Path('resources/[qbx]/shift_hud/web/src/stores/stats.ts');s=p.read_text().replace('    // True square at a 16:9 preview (0.12 * 16/9), matching\n    // UpdateMinimapPosition\'s targetHeight = targetWidth * aspectRatio.','    // Preview dimensions match the 16:9 reference.');p.write_text(s)
