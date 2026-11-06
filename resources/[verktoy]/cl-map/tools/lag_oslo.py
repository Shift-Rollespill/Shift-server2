"""Lager «Oslo»-kartet (data/kart/oslo.json) for webkartskaperen.

Bruk: python -I lag_oslo.py   (overskriver data/kart/oslo.json)

Oslo lagt over Los Santos etter geografien: fjorden i sør, sentrum ved vannet, vestkanten
(Frogner, Majorstuen, Skøyen) mot vest, østkanten (Grønland, Tøyen, Grünerløkka) mot øst,
Ekeberg/Nordstrand i åsene i sørøst og Marka i nord. Romerike med Lillestrøm og Øyeren ligger
i Blaine County. Faste krav: MRPD = Oslo politihus (Grønland), Pillbox = Ullevål sykehus.
Ingen slott eller storting. Alt kan endres i kartskaperen etterpå.
"""
import json
import os
import time
import urllib.request

HER = os.path.dirname(os.path.abspath(__file__))
RES = os.path.dirname(HER)
UT = os.path.join(RES, 'data', 'kart', 'oslo.json')
SKILT = os.path.join(RES, 'data', 'skilt')

# GTA-sone → (navn, type). Steder med samme navn slås sammen.
SONER = {
    # Sentrum og indre by
    'DOWNT': ('Sentrum', 'bydel'), 'PBOX': ('Ullevål', 'bydel'), 'LEGSQU': ('Youngstorget', 'strok'),
    'SKID': ('Grønland', 'bydel'), 'TEXTI': ('Tøyen', 'bydel'), 'ALTA': ('St. Hanshaugen', 'bydel'),
    'VINE': ('Bislett', 'bydel'), 'HAWICK': ('Sagene', 'bydel'), 'DTVINE': ('Torshov', 'bydel'),
    'EAST_V': ('Grünerløkka', 'bydel'),
    # Vestkanten
    'WVINE': ('Blindern', 'bydel'), 'BURTON': ('Majorstuen', 'bydel'), 'ROCKF': ('Frogner', 'bydel'),
    'KOREAT': ('Briskeby', 'bydel'), 'MOVIE': ('Marienlyst', 'strok'), 'MORN': ('Smestad', 'bydel'),
    'RICHM': ('Vinderen', 'bydel'), 'RGLEN': ('Holmenkollen', 'bydel'), 'GOLF': ('Bogstad', 'strok'),
    'DELPE': ('Skøyen', 'bydel'), 'DELBE': ('Bygdøy', 'bydel'), 'PBLUFF': ('Lysaker', 'bydel'),
    # Sjøsiden
    'VESP': ('Aker brygge', 'bydel'), 'VCANA': ('Tjuvholmen', 'strok'), 'BEACH': ('Sørenga', 'strok'),
    'DELSOL': ('Bjørvika', 'bydel'), 'LOSPUER': ('Bjørvika', 'bydel'), 'AIRP': ('Fornebu', 'bydel'),
    # Østkanten og søndre
    'STRAW': ('Gamlebyen', 'bydel'), 'CHAMH': ('Kampen', 'bydel'), 'DAVIS': ('Holmlia', 'bydel'),
    'RANCHO': ('Mortensrud', 'bydel'), 'LMESA': ('Vålerenga', 'bydel'), 'MIRR': ('Helsfyr', 'bydel'),
    'MURRI': ('Ekeberg', 'bydel'), 'EBURO': ('Nordstrand', 'bydel'), 'PALHIGH': ('Ljan', 'bydel'),
    'STAD': ('Valle Hovin', 'strok'),
    # Havna
    'ZP_ORT': ('Sydhavna', 'bydel'), 'ELYSIAN': ('Sjursøya', 'bydel'), 'BANNING': ('Grønlia', 'strok'),
    'CYPRE': ('Kongshavn', 'strok'), 'TERMINA': ('Ormsund', 'strok'),
    # Marka og nord
    'CHIL': ('Vettakollen', 'natur'), 'OBSERV': ('Tryvann', 'natur'), 'GALLI': ('Sognsvann', 'natur'),
    'BAYTRE': ('Maridalen', 'natur'), 'LACT': ('Maridalsvannet', 'vann'), 'HORS': ('Bjerke', 'strok'),
    'TATAMO': ('Østmarka', 'natur'), 'NOOSE': ('Beredskapssenteret', 'strok'),
    'TONGVAH': ('Bærumsmarka', 'natur'), 'TONGVAV': ('Sørkedalen', 'natur'), 'GREATC': ('Nordmarka', 'natur'),
    'CMSW': ('Krokskogen', 'natur'), 'BHAMCA': ('Bærum', 'bydel'), 'BANHAMCA': ('Bærum', 'bydel'),
    # Romerike og videre (Blaine County)
    'ALAMO': ('Øyeren', 'vann'), 'GALFISH': ('Fetsund', 'bydel'), 'DESRT': ('Romerike', 'natur'),
    'HARMO': ('Kløfta', 'bydel'), 'JAIL': ('Ila', 'strok'), 'ARMYB': ('Rena leir', 'strok'),
    'ZANCUDO': ('Glomma', 'vann'), 'MTCHIL': ('Norefjell', 'natur'), 'HUMLAB': ('Kjeller', 'strok'),
    'PALFOR': ('Hurdal', 'natur'),
}

# Byer (store etiketter): navn, x, y
BYER = [
    ('Oslo', 60, -480), ('Lillestrøm', 1880, 3740), ('Jessheim', 2170, 4790), ('Hamar', -150, 6360),
    ('Sandvika', -3080, 1220),
]

# Plassering av etiketter som ellers havner ute i vannet eller bak andre navn
POS = {'Bygdøy': (-1690, -1020), 'Fornebu': (-1200, -2560), 'Øyeren': (900, 4050)}

# Forelder-sted for bydelene i Oslo
I_OSLO = {'Sentrum', 'Ullevål', 'Grønland', 'Tøyen', 'St. Hanshaugen', 'Bislett', 'Sagene', 'Torshov',
          'Grünerløkka', 'Blindern', 'Majorstuen', 'Frogner', 'Briskeby', 'Smestad', 'Vinderen',
          'Holmenkollen', 'Skøyen', 'Bygdøy', 'Aker brygge', 'Bjørvika', 'Gamlebyen', 'Kampen',
          'Holmlia', 'Mortensrud', 'Vålerenga', 'Helsfyr', 'Ekeberg', 'Nordstrand', 'Ljan', 'Sydhavna',
          'Sjursøya', 'Youngstorget', 'Marienlyst', 'Bogstad', 'Tjuvholmen', 'Sørenga', 'Valle Hovin',
          'Grønlia', 'Kongshavn', 'Ormsund', 'Bjerke'}
I_LILLESTROM = {'Kjeller', 'Fetsund'}

# GTA-gate → (navn, nummer, klasse, skiltstil)
GATER = {
    # Hovedveier med skilt
    'Los Santos Freeway': ('E6', 'E6', 'motorvei', 'europavei'),
    'Senora Fwy': ('E6', 'E6', 'motorvei', 'europavei'),
    'Olympic Fwy': ('E18', 'E18', 'motorvei', 'europavei'),
    'Del Perro Fwy': ('E18', 'E18', 'motorvei', 'europavei'),
    'Great Ocean Hwy': ('E16', 'E16', 'motorvei', 'europavei'),
    'Palomino Fwy': ('Rv 22', 'Rv 22', 'motorvei', 'riksvei'),
    'Route 68': ('Rv 2', 'Rv 2', 'hovedvei', 'riksvei'),
    'La Puerta Fwy': ('Ring 3', 'Ring 3', 'motorvei', 'ring'),
    'Las Lagunas Blvd': ('Ring 1', 'Ring 1', 'hovedvei', 'ring'),
    'Cavalry Blvd': ('Ring 2', 'Ring 2', 'hovedvei', 'ring'),
    'Elysian Fields Fwy': ('Mosseveien', 'Rv 190', 'motorvei', 'riksvei'),
    'New Empire Way': ('Snarøyveien', None, 'hovedvei', None),
    'Autopia Pkwy': ('Fornebuveien', None, 'hovedvei', None),
    # Sentrum
    'Vespucci Blvd': ('Karl Johans gate', None, 'hovedvei', None),
    'San Andreas Ave': ('Grensen', None, 'hovedvei', None),
    'Power St': ('Akersgata', None, 'gate', None),
    'Elgin Ave': ('Kirkegata', None, 'gate', None),
    'Alta St': ('Storgata', None, 'hovedvei', None),
    'Adam\'s Apple Blvd': ('Pilestredet', None, 'gate', None),
    'Integrity Way': ('Dronningens gate', None, 'gate', None),
    'Capital Blvd': ('Prinsens gate', None, 'gate', None),
    'Innocence Blvd': ('Schweigaards gate', None, 'hovedvei', None),
    'Strawberry Ave': ('Tøyengata', None, 'gate', None),
    'Davis Ave': ('Trondheimsveien', None, 'hovedvei', None),
    'Dutch London St': ('Kirkeveien', None, 'hovedvei', None),
    'Popular St': ('Kongsveien', None, 'gate', None),
    'Hawick Ave': ('Thorvald Meyers gate', None, 'gate', None),
    'Mirror Park Blvd': ('Strømsveien', None, 'gate', None),
    'Carson Ave': ('Waldemar Thranes gate', None, 'gate', None),
    'Prosperity St': ('Hegdehaugsveien', None, 'gate', None),
    'Palomino Ave': ('Uelands gate', None, 'gate', None),
    'Vinewood Blvd': ('Bogstadveien', None, 'gate', None),
    # Vest
    'Boulevard Del Perro': ('Bygdøy allé', None, 'hovedvei', None),
    'North Rockford Dr': ('Frognerveien', None, 'gate', None),
    'South Rockford Dr': ('Drammensveien', None, 'hovedvei', None),
    'West Eclipse Blvd': ('Holmenkollveien', None, 'hovedvei', None),
    'Marlowe Dr': ('Tryvannsveien', None, 'gate', None),
    'Bay City Ave': ('Stranden', None, 'gate', None),
    'Magellan Ave': ('Tjuvholmen allé', None, 'gate', None),
    # Øst og sør
    'El Rancho Blvd': ('Enebakkveien', None, 'hovedvei', None),
    'El Burro Blvd': ('Ljabruveien', None, 'gate', None),
    'Baytree Canyon Rd': ('Maridalsveien', None, 'hovedvei', None),
    'Exceptionalists Way': ('Flyplassveien', None, 'gate', None),
}

KATEGORIER = {
    'politi': {'navn': 'Politi', 'farge': '#2F6FD6', 'ikon': 'shield-halved'},
    'helse': {'navn': 'Sykehus og helse', 'farge': '#E5484D', 'ikon': 'hospital'},
    'transport': {'navn': 'Transport', 'farge': '#3E8EDE', 'ikon': 'plane'},
    'natur': {'navn': 'Natur og park', 'farge': '#3FAE5A', 'ikon': 'tree'},
    'moro': {'navn': 'Underholdning og sport', 'farge': '#D55BC6', 'ikon': 'star'},
    'bil': {'navn': 'Bil', 'farge': '#5E6E86', 'ikon': 'car'},
    'service': {'navn': 'Tjenester', 'farge': '#8E8E93', 'ikon': 'building'},
    'mat': {'navn': 'Mat og drikke', 'farge': '#F28C38', 'ikon': 'utensils'},
    'butikk': {'navn': 'Butikk', 'farge': '#E8B630', 'ikon': 'cart-shopping'},
}

# Viktige punkter: navn, kategori, ikon, x, y, vises fra zoom
PUNKTER = [
    ('Oslo politihus', 'politi', 'shield-halved', 441, -982, 4.0),
    ('Ullevål sykehus', 'helse', 'hospital', 298, -584, 4.0),
    ('Fornebu lufthavn', 'transport', 'plane', -1037, -2737, 3.5),
    ('Ila fengsel', 'service', 'building-lock', 1846, 2586, 4.5),
    ('Rena leir', 'service', 'flag', -2075, 3250, 4.5),
    ('Valle Hovin', 'moro', 'futbol', -324, -1968, 5.0),
    ('Bjerke travbane', 'moro', 'horse', 1148, 82, 5.0),
    ('Bogstad golfbane', 'natur', 'golf-ball-tee', -1366, 56, 5.0),
    ('Youngstorget', 'natur', 'tree', 195, -935, 5.5),
    ('Tryvannstårnet', 'natur', 'tower-observation', -438, 1076, 5.0),
    ('Bilforhandler', 'bil', 'car', -45, -1098, 5.5),
]

SKILT_FIL = {
    ('europavei', 'E6'): 'Riksvei_E_6.svg', ('europavei', 'E18'): 'Riksvei_E_18.svg', ('europavei', 'E16'): 'Riksvei_E_16.svg',
    ('riksvei', 'Rv 22'): 'Riksvei_22.svg', ('riksvei', 'Rv 2'): 'Riksvei_2.svg', ('riksvei', 'Rv 190'): 'Riksvei_190.svg',
    ('ring', 'Ring 1'): 'Vei_Ring1.svg', ('ring', 'Ring 2'): 'Vei_Ring2.svg', ('ring', 'Ring 3'): 'Vei_Ring3.svg',
}


def hent_skilt(fil):
    """Wikimedia Commons (offentlig eiendom), med cache i data/skilt. None hvis den mangler."""
    sti = os.path.join(SKILT, fil)
    if os.path.exists(sti):
        return open(sti, encoding='utf-8').read()
    body = None
    for forsok in range(3):
        time.sleep(4 + forsok * 12)   # Wikimedia gir 429 ved raske kall
        try:
            req = urllib.request.Request('https://commons.wikimedia.org/wiki/Special:FilePath/' + fil,
                                         headers={'User-Agent': 'ShiftRP-cl-map/1.0 (kartskaper; Shift RP)'})
            with urllib.request.urlopen(req, timeout=20) as r:
                body = r.read().decode('utf-8')
            break
        except Exception as e:
            feil = e
            if '404' in str(e):
                break
    if body is None:
        print('  skilt mangler:', fil, feil)
        return None
    if '<svg' not in body or len(body) > 60000:
        return None
    os.makedirs(SKILT, exist_ok=True)
    open(sti, 'w', encoding='utf-8').write(body)
    return body


def main():
    gater = {g['navn'] for g in json.load(open(os.path.join(RES, 'html', 'data', 'veier.json'), encoding='utf-8'))['gater'] if g['navn']}
    soner = json.load(open(os.path.join(RES, 'html', 'data', 'gtasoner.json'), encoding='utf-8'))
    nid = 0

    def ny():
        nonlocal nid
        nid += 1
        return nid

    steder, per = [], {}
    for navn, x, y in BYER:
        s = {'id': ny(), 'navn': navn, 'type': 'by', 'soner': [], 'pos': {'x': x, 'y': y}, 'minZoom': 0}
        steder.append(s)
        per[navn] = s
    for kode, (navn, typ) in SONER.items():
        if kode not in soner:
            print('  ukjent sone', kode)
            continue
        s = per.get(navn)
        if not s:
            s = {'id': ny(), 'navn': navn, 'type': typ, 'soner': []}
            if navn in POS:
                s['pos'] = {'x': POS[navn][0], 'y': POS[navn][1]}
            steder.append(s)
            per[navn] = s
        s['soner'].append(kode)
    for s in steder:
        if s['navn'] in I_OSLO:
            s['forelder'] = per['Oslo']['id']
        elif s['navn'] in I_LILLESTROM:
            s['forelder'] = per['Lillestrøm']['id']

    veier = []
    for gta, (navn, nummer, klasse, stil) in GATER.items():
        if gta not in gater:
            print('  ukjent gate', gta)
            continue
        v = {'id': ny(), 'navn': navn, 'gtaGate': gta, 'klasse': klasse, 'linjer': [],
             'tekstAvstand': 450 if klasse == 'motorvei' else 380, 'skiltAvstand': 650}
        if nummer:
            v['nummer'] = nummer
        if stil:
            svg = hent_skilt(SKILT_FIL[(stil, nummer)])
            v['skilt'] = {'stil': stil, 'svg': svg, 'kilde': SKILT_FIL[(stil, nummer)].replace('_', ' ') + ' · Wikimedia Commons' if svg else None}
        else:
            v['skilt'] = {'stil': 'ingen'}
        veier.append(v)

    punkter = [{'id': ny(), 'navn': n, 'kategori': k, 'ikon': i, 'x': x, 'y': y, 'minZoom': z} for n, k, i, x, y, z in PUNKTER]
    kart = {'navn': 'Oslo', 'versjon': 1, 'nesteId': nid, 'steder': steder, 'veier': veier, 'punkter': punkter,
            'bilder': [], 'aktiveGtaSoner': {}, 'kategorier': KATEGORIER}
    os.makedirs(os.path.dirname(UT), exist_ok=True)
    json.dump(kart, open(UT, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
    print(f'Oslo: {len(steder)} steder, {len(veier)} veier ({sum(1 for v in veier if v["skilt"].get("svg"))} med skilt fra Wikimedia), {len(punkter)} punkter -> {UT}')


if __name__ == '__main__':
    main()
