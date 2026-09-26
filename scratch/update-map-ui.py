from pathlib import Path
p=Path('resources/[qbx]/shift_hud/web/src/components/Minimap/main.tsx')
s=p.read_text(encoding='utf-8')
s="import { useRef } from 'react';\n"+s
s=s.replace('Transition, useMantineTheme','useMantineTheme')
s=s.replace('const { visibility, top, left, width, height }','const { visibility, scale, top, left, width, height }')
a=s.index("  useNuiEvent('MINIMAP_SHOW'")
b=s.index('  useNuiEvent<Partial<MinimapStore>>',a)
s=s[:a]+s[b:]
a=s.index('  const roundedHeading')
b=s.index('  return (',a)
s=s[:a]+'''  // Unwrap north crossings so 359 -> 0 turns one degree, not a full circle.
  const compassAngle = useRef(heading || 0);
  const delta = (((heading || 0) - compassAngle.current + 540) % 360 + 360) % 360 - 180;
  compassAngle.current += delta;
  const roundedHeading = compassAngle.current;
  const RouteArrow = ROUTE_ARROWS[routeDirection] || MdStraight;

'''+s[b:]
s=s.replace('    <Transition mounted={visibility} transition="scale" duration={300} timingFunction="ease">\n      {(transStyles) => (','')
s=s.replace('top: `${(top - verticalOffset) * 100}vh`,','top: `${top * 100}vh`,').replace('height: `${circleHeight * 100}vh`,','height: `${height * 100}vh`,')
s=s.replace('            ...transStyles,', '''            transform: `scale(${scale})`,
            transformOrigin: '50% 50%',
            visibility: visibility ? 'visible' : 'hidden',
            fontFamily: "'Barlow Condensed Native', sans-serif",''')
s=s.replace("border: '0.2vw solid rgba(255,255,255,0.95)',","border: '0.12vw solid rgba(255,255,255,0.95)',\n              boxSizing: 'border-box',")
s=s.replace("left: '35%',","left: '50%',").replace("width: '29vw',","width: '160%',")
s=s.replace("top: 'calc(100% + 0.6vh)',","top: 'calc(100% + 1.8vh)',")
s=s.replace("transition: 'transform 0.25s linear',","transition: 'transform 0.25s linear',")
s=s.replace("                  color: theme.other.text,", "                  transition: 'transform 0.25s linear',\n                  color: label === 'N' ? '#111' : theme.other.text,\n                  background: label === 'N' ? '#fff' : undefined,\n                  padding: label === 'N' ? '0 0.15vw' : undefined,")
s=s.replace('            size="0.9vw"','            size="1.2vw"')
s=s.replace('        >\n          {/* Border', '''        >
          <Text pos="absolute" fw={900} fs="italic" size="1.2vw"
            style={{ left: '50%', top: '-5vh', transform: 'translateX(-50%)',
              color: '#fff', textShadow: '0 1px 3px #000' }}>
            {String(Math.round(heading || 0) % 360).padStart(3, '0')}°
          </Text>
          {/* Border''')
s=s.replace('      )}\n    </Transition>','')
p.write_text(s,encoding='utf-8')
