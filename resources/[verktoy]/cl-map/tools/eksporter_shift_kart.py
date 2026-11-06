"""Lager nye shift_kart-sider (minimap-teksturer) av kartet i cl-map med navn, skilt og punkter.

Bruk: python -I eksporter_shift_kart.py <light|dark> [k] [z]
  k = hvor mange ganger større etikettene tegnes enn i NUI-kartet (standard 5)
  z = hvilken zoom som bestemmer hva som vises (standard 6.75 ≈ nesten alt)

Steg:
 1. Fargelegger print-z6 tapsfritt (tools/kilde → eksport/cache/<tema>, ca. 2–3 min første gang).
 2. Starter en lokal webserver i ressursmappen og tegner etikettene med Edge (tools/etikett_sider.mjs).
 3. Legger etikettene oppå kartet, ruller hver side 1536 px slik GTA forventer, koder DXT5 og
    skriver minimap_<r>_<c>.ytd + minimap_sea_<r>_<c>.ytd med header fra dagens shift_kart.
 4. Kopierer resten av shift_kart til eksport/shift_kart_ny, klar til å bytte inn.
Dagens shift_kart blir aldri endret (filene der er hardlenket til prod).
"""
import os
import sys
import json
import shutil
import threading
import subprocess
import functools
import http.server
import numpy as np
from PIL import Image

HER = os.path.dirname(os.path.abspath(__file__))
RES = os.path.dirname(HER)
sys.path.insert(0, HER)
from ytd import les_side, skriv_side, koder_dxt5, gi_tekstur_nytt_navn  # noqa: E402

SHIFT_KART = os.path.normpath(os.path.join(RES, '..', '..', '[sanders-ting]', 'shift_kart'))
RULL = 1536


def status(t):
    print('STATUS: ' + t, flush=True)


def lag_kartfliser(tema, cache):
    merke = os.path.join(cache, 'ferdig.txt')
    pal = os.path.getmtime(os.path.join(HER, 'palette.json'))
    if os.path.exists(merke) and os.path.getmtime(merke) > pal:
        status(f'bruker ferdige {tema}-fliser fra cache')
        return
    status(f'fargelegger z6 ({tema}) – tar et par minutter')
    shutil.rmtree(cache, ignore_errors=True)
    subprocess.run([sys.executable, '-I', os.path.join(HER, 'recolor3.py'),
                    os.path.join(HER, 'kilde', 'print'), os.path.join(HER, 'kilde', 'game'), cache, tema, '6',
                    '--png', cache], check=True)
    open(merke, 'w').write('ok')


def tegn_etiketter(tema, k, z, ut):
    os.makedirs(ut, exist_ok=True)
    class Stille(http.server.SimpleHTTPRequestHandler):
        def log_message(self, *a):
            pass
    srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), functools.partial(Stille, directory=RES))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    url = f'http://127.0.0.1:{srv.server_address[1]}/html/index.html?eksport={tema}&k={k}&z={z}'
    if os.environ.get('CLMAP_KARTDATA'):
        url += '&kart=' + os.environ['CLMAP_KARTDATA']
    status('tegner etiketter i Edge')
    p = subprocess.run(['node', os.path.join(HER, 'etikett_sider.mjs'), url, ut], capture_output=True, text=True)
    srv.shutdown()
    for linje in p.stdout.splitlines():
        if linje.startswith('STATUS:'):
            print(linje, flush=True)
    if p.returncode != 0:
        raise RuntimeError('Edge/etiketter feilet: ' + p.stderr[-500:])


def side_bilde(cache, r, c):
    blokk = np.zeros((4096, 4096, 4), np.uint8)
    for i in range(16):
        for j in range(16):
            p = os.path.join(cache, '6', str(c * 16 + i), f'{r * 16 + j}.png')
            if os.path.exists(p):
                blokk[j * 256:(j + 1) * 256, i * 256:(i + 1) * 256] = np.asarray(Image.open(p).convert('RGBA'))
    return blokk


def lag_sider(tema, k, z, eksport):
    """Fargelagt kart + etiketter for ett tema → liste med (r, c, rgba-side) og forhåndsvisning."""
    cache = os.path.join(eksport, 'cache', tema)
    lag_kartfliser(tema, cache)
    etik = os.path.join(eksport, 'etiketter', tema)
    tegn_etiketter(tema, k, z, etik)
    forh = Image.new('RGBA', (1024, 1536))
    sider = []
    for r in range(3):
        for c in range(2):
            kart = Image.fromarray(side_bilde(cache, r, c))
            kart.alpha_composite(Image.open(os.path.join(etik, f'etiketter_{r}_{c}.png')).convert('RGBA'))
            forh.paste(kart.resize((512, 512), Image.LANCZOS), (c * 512, r * 512))
            sider.append((r, c, kart))
    forh.save(os.path.join(eksport, f'forhandsvisning_{tema}.png'))
    return sider


def koder(kart):
    return koder_dxt5(np.ascontiguousarray(np.roll(np.asarray(kart), RULL, axis=1)))


def main():
    tema = sys.argv[1] if len(sys.argv) > 1 else 'begge'
    k = float(sys.argv[2]) if len(sys.argv) > 2 else 5
    z = float(sys.argv[3]) if len(sys.argv) > 3 else 6.75
    if tema not in ('light', 'dark', 'begge'):
        raise SystemExit('tema må være light, dark eller begge')
    if not os.path.isdir(os.path.join(SHIFT_KART, 'stream', 'ytd')):
        raise SystemExit(f'fant ikke shift_kart i {SHIFT_KART}')
    eksport = os.path.join(RES, 'eksport')
    ny = os.path.join(eksport, 'shift_kart_ny')
    hoved = 'dark' if tema == 'dark' else 'light'

    # Kopi av shift_kart (ikke hardlenker – de peker til prod) med nye ytd-sider
    status('kopierer shift_kart til eksport/shift_kart_ny')
    shutil.rmtree(ny, ignore_errors=True)
    shutil.copytree(SHIFT_KART, ny, copy_function=shutil.copyfile)
    ytd_ny = os.path.join(ny, 'stream', 'ytd')
    for f in os.listdir(ytd_ny):
        if f.startswith('kartmrk_'):
            os.remove(os.path.join(ytd_ny, f))

    status(f'lager {"lyse" if hoved == "light" else "mørke"} sider')
    for r, c, kart in lag_sider(hoved, k, z, eksport):
        status(f'side {r}_{c}: koder DXT5')
        dxt = koder(kart)
        for navn in (f'minimap_{r}_{c}.ytd', f'minimap_sea_{r}_{c}.ytd'):
            header, sysdel, gammel = les_side(os.path.join(SHIFT_KART, 'stream', 'ytd', navn))
            # Grafikkdelen er teksturen + litt utfylling på slutten; bytt bare teksturbytene.
            assert len(gammel) >= len(dxt), 'uventet størrelse på siden'
            os.remove(os.path.join(ytd_ny, navn))
            skriv_side(os.path.join(ytd_ny, navn), header, sysdel, dxt + gammel[len(dxt):])

    manifest = os.path.join(ny, 'fxmanifest.lua')
    if tema == 'begge':
        # Mørke sider med egne navn (kartmrk_<r>_<c>, tekstur kartmrk_sea_<r>_<c>) + skriptet som bytter.
        status('lager mørke sider (natt og tunnel)')
        for r, c, kart in lag_sider('dark', k, z, eksport):
            status(f'mørk side {r}_{c}: koder DXT5')
            dxt = koder(kart)
            header, sysdel, gammel = les_side(os.path.join(SHIFT_KART, 'stream', 'ytd', f'minimap_{r}_{c}.ytd'))
            sysdel, _ = gi_tekstur_nytt_navn(sysdel, f'kartmrk_sea_{r}_{c}')
            skriv_side(os.path.join(ytd_ny, f'kartmrk_{r}_{c}.ytd'), header, sysdel, dxt + gammel[len(dxt):])
        shutil.copyfile(os.path.join(HER, 'shift_kart_mork.lua'), os.path.join(ny, 'mork.lua'))
        m = open(manifest, encoding='utf-8').read()
        if "'mork.lua'" not in m:
            m = m.replace("client_script 'client.lua'", "client_script 'client.lua'\nclient_script 'mork.lua'")
            open(manifest, 'w', encoding='utf-8', newline='').write(m)
    status('pakker eksport/shift_kart_ny.zip')
    shutil.make_archive(os.path.join(eksport, 'shift_kart_ny'), 'zip', eksport, 'shift_kart_ny')
    json.dump({'tema': tema, 'k': k, 'z': z}, open(os.path.join(eksport, 'siste_eksport.json'), 'w'))
    status(f'FERDIG: eksport/shift_kart_ny (forhåndsvisning: eksport/forhandsvisning_{hoved}.png)')


if __name__ == '__main__':
    main()
