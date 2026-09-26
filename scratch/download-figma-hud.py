import json, re, pathlib, subprocess, concurrent.futures
root = pathlib.Path('resources/[qbx]/shift_hud/web/src/assets/figma')
root.mkdir(parents=True, exist_ok=True)
contexts = json.loads(pathlib.Path('scratch/figma-hud-context.json').read_text())
assets = {}
for key, code in contexts.items():
    prefix = {'design0':'player-row','design1':'gas','6:3358':'player-sheet','7:3365':'electric','7:3424':'locked'}[key]
    for name, url in re.findall(r'const (\w+) = "(https://[^\"]+)";', code):
        assets[prefix + '-' + name + '.svg'] = url
def download(item):
    name, url = item
    data = subprocess.check_output(['curl.exe', '-f', '-sS', '-L', '--max-time', '40', url])
    if b'<svg' not in data[:1000]:
        raise ValueError('Not SVG: ' + name)
    (root/name).write_bytes(data)
with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
    list(pool.map(download, assets.items()))
(root/'sources.json').write_text(json.dumps({'file':'https://www.figma.com/design/DfzqjAlRFLlQ5fozcJhLR5/Shift-2.0-Hud','assets': assets},indent=2))
print(f'Downloaded {len(assets)} exact Figma SVG exports')
