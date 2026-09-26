from pathlib import Path
root=Path('resources/[qbx]/shift_hud')
def edit(path, changes):
    p=root/path
    text=p.read_text(encoding='utf-8')
    for old,new in changes:
        if old not in text: raise ValueError(f'Missing in {path}: {old[:80]}')
        text=text.replace(old,new)
    p.write_text(text,encoding='utf-8')
edit('web/src/components/Vehicle/main.tsx',[
 ('import { CircularSpeedGauge, VehicleGaugeCluster } from "../VehicleGauge/main";', 'import { FigmaVehicleHud } from "../VehicleGauge/FigmaHud";'),
 ('<CircularSpeedGauge','<FigmaVehicleHud'),
 ('            isElectric={isElectric}\n          />\n          <VehicleGaugeCluster','            isElectric={isElectric}\n            engineHealth={smoothEngineHealth}'),
 ('                  talking={talking}\n                />','                  talking={talking}\n                  voice={voice}\n                />'),
])
edit('web/src/components/Settings/main.tsx',[
 ('import { CircularSpeedGauge, VehicleGaugeCluster } from "../VehicleGauge/main";', 'import { FigmaVehicleHud } from "../VehicleGauge/FigmaHud";'),
 ('<CircularSpeedGauge speed={86} speedUnit="KMT" gear="4" rpm={62} isElectric={false} />\n      <VehicleGaugeCluster fuel={60} seatbeltOn={true} locked={true} />','<FigmaVehicleHud speed={86} speedUnit="KMT" gear="4" rpm={62} isElectric={false} fuel={60} seatbeltOn={true} locked={true} />'),
 ('title="Sirkulær"\n          description="Ny sirkulær fartsmåler"','title="Shift 2.0"\n          description="Fartsmåleren fra Figma"'),
 ('description="Egendefinert design med progresjonsring"','description="Shift 2.0 med progresjonsringer"'),
])
edit('web/src/stores/settings.ts', [('playerStatusIndicator: "square",','playerStatusIndicator: "ring",'),('vehicleHudStyle: "speedometer-column",','vehicleHudStyle: "circular",')])
edit('configs/config.lua', [("playerStatusIndicator = 'square',","playerStatusIndicator = 'ring',"),("vehicleHudStyle = 'speedometer-column',","vehicleHudStyle = 'circular',")])
edit('web/src/stores/stats.ts', [('isHelicopter: isEnvBrowser() ? true : false,','isHelicopter: false,')])

p=root/'web/src/components/PlayerRing/main.tsx'
text=p.read_text(encoding='utf-8')
text=text.replace('const RING_BG_COLOR = "#161616";', 'const RING_BG_COLOR = "transparent";')
text=text.replace('const HALO_RADIUS = 48;', 'const HALO_RADIUS = 50;')
text=text.replace('const ARC_RADIUS = 44.5;', 'const ARC_RADIUS = 42.65;')
text=text.replace('const ARC_STROKE_WIDTH = 8;', 'const ARC_STROKE_WIDTH = 8.37;')
text=text.replace('  size = "md",\n}: {\n  value:', '  size = "md",\n  stressFill = false,\n}: {\n  value:')
text=text.replace('  showArc?: boolean;', '  showArc?: boolean;\n  stressFill?: boolean;')
text=text.replace('Math.max(0, Math.min(value, 100))','Number.isFinite(value) ? Math.max(0, Math.min(value, 100)) : 0')
text=text.replace('fill={RING_TRACK_COLOR} fillOpacity={0.69}', 'fill={stressFill ? "#161616" : RING_TRACK_COLOR} fillOpacity={0.69}')
text=text.replace('strokeOpacity={1}', 'strokeOpacity={0.69}')
text=text.replace('strokeLinecap="round"','strokeLinecap="butt"')
text=text.replace('rotate(-90 ${RING_CENTER} ${RING_CENTER})','rotate(0 ${RING_CENTER} ${RING_CENTER})')
text=text.replace('      <svg\n        viewBox={icon.viewBox}', '''      {stressFill && <Box style={{
        position: "absolute", inset: 0, borderRadius: "50%",
        background: `conic-gradient(from 90deg, ${ringColor} ${clamped}%, transparent 0)`, opacity: 0.69,
      }} />}
      <svg
        viewBox={icon.viewBox}''')
text=text.replace('fillOpacity={0.95}', 'fillOpacity={0.69}')
text=text.replace('  talking,\n  size = "md",', '  talking,\n  voice = 3,\n  size = "md",')
text=text.replace('  talking: string | boolean;', '  talking: string | boolean;\n  voice?: number;')
text=text.replace('value={100}\n          icon={RING_ICON_PATHS[micIcon]}', 'value={voice <= 1.5 ? 25 : voice <= 3 ? 50 : 100}\n          icon={RING_ICON_PATHS[micIcon]}')
text=text.replace('ringColor={micState === "off" ? RING_TRACK_COLOR : RING_COLORS.high}', 'ringColor={micState === "off" ? RING_WHITE : RING_COLORS.high}')
text=text.replace('            width: 3,','            width: 1,')
text=text.replace('      {stress > 0 && (\n        <RingIcon','      {stress > 0 && (\n        <>\n        <Box style={{ width: 1, height: size === "sm" ? "2.6vh" : "3.1vh", background: "rgba(0,0,0,.7)" }} />\n        <RingIcon')
text=text.replace('ringColor={RING_TRACK_COLOR}\n          bgColor={RING_TRACK_COLOR}', 'ringColor={stress >= 90 ? "#EF2222" : stress >= 50 ? RING_COLORS.critical : stress >= 25 ? RING_COLORS.low : RING_COLORS.medium}\n          bgColor="transparent"\n          stressFill')
text=text.replace('          showArc={false}\n        />\n      )}', '          showArc={false}\n        />\n        </>\n      )}')
p.write_text(text,encoding='utf-8')
