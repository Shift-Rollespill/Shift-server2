import json, pathlib
root=pathlib.Path('resources/[qbx]/shift_hud/web/src/assets/figma').resolve()
data_path=root.parents[1]/'components/VehicleGauge/figmaLayers.json'
data=json.loads(data_path.read_text())
ids={'5:707','5:711','5:712','5:746','5:760'}
rows=[r for r in data['gas'] if r['id'] in ids or 730<=int(r['id'].split(':')[1])<=745]
used={r['asset'] for r in rows}|{'gas-imgGroup7.svg','gas-imgGroup.svg','gas-imgVector1.svg','locked-imgVector7.svg'}
sources=json.loads((root/'sources.json').read_text())
for name in sources['assets']:
    path=(root/name).resolve()
    assert path.parent == root
    if name not in used: path.unlink()
sources['assets']={name:url for name,url in sources['assets'].items() if name in used}
(root/'sources.json').write_text(json.dumps(sources,indent=2)+'\n')
data_path.write_text(json.dumps({'gas': rows},indent=2)+'\n')
print(f'Kept {len(used)} exported assets used by the HUD')
