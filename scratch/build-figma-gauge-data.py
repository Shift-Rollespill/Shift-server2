import json, re, pathlib, xml.etree.ElementTree as ET
base=pathlib.Path('resources/[qbx]/shift_hud/web/src')
contexts=json.loads(pathlib.Path('scratch/figma-hud-context.json').read_text())
nodes={n.attrib.get('id'):n.attrib for n in ET.parse('scratch/figma-hud-metadata.xml').iter()}
def measure(token, dim):
    if token.endswith('%'): return float(token[:-1])*dim/100
    if token.endswith('px'): return float(token[:-2])
    if '/' in token:
        a,b=token.split('/'); return float(a)/float(b)*dim
    return float(token)*4
def layers(key, root_id, prefix):
    root=nodes[root_id]; ox=float(root['x']); oy=float(root['y'])
    code=contexts[key]; output=[]
    for match in re.finditer(r'<div className="([^"]*)" data-node-id="([^"]+)"[^>]*>(.*?)(?=<[^>]+data-node-id=|$)',code,re.S):
        cls, node_id, body=match.groups()
        img=re.search(r'src=\{(\w+)\}',body)
        if not img or node_id not in nodes: continue
        n=nodes[node_id]; x=float(n['x']); y=float(n['y']); w=float(n['width']); h=float(n['height'])
        inner=re.search(r'<div className="([^"]+)"',body)
        if inner:
            c=inner[1]; inset=re.search(r'inset-\[([^\]]+)\]',c)
            offsets={}
            if inset:
                vals=inset[1].split('_'); offsets=dict(zip(['top','right','bottom','left'],vals))
            else:
                for side,v in re.findall(r'(top|right|bottom|left)-(\[[^\]]+\]|[\d/]+)',c): offsets[side]=v.strip('[]')
            l=measure(offsets.get('left','0'),w); r=measure(offsets.get('right','0'),w)
            t=measure(offsets.get('top','0'),h); b=measure(offsets.get('bottom','0'),h)
            x+=l; y+=t; w-=l+r; h-=t+b
        output.append({'id':node_id,'asset':prefix+'-'+img[1]+'.svg','x':round(x-ox,3),'y':round(y-oy,3),'width':round(w,3),'height':round(h,3)})
    return output
gas=layers('design1','7:3408','gas')
electric=layers('7:3365','7:3365','electric')
print(json.dumps(gas,indent=2))
(base/'components/VehicleGauge/figmaLayers.json').write_text(json.dumps({'gas':gas,'electric':electric},indent=2)+'\n')
