import { useEffect, useState } from 'react';
import { listings, me, properties, vehicles } from '../data';
import * as I from '../icons';
import { fetchNui } from '../nui';
import { useStore } from '../store';
import { Icon, PageTitle, Search, Sheet, SheetRow, SkeletonList, Spacer, useLoading, bgOf } from '../ui';
import { CameraSheet } from '../ui/camera';


const ICON = { car: I.faCarSide, house: I.faHouse, wrench: I.faWrench } as const;
const initialsOf = (n: string) => n.split(' ').map((w) => w[0] ?? '').join('').slice(0, 2).toUpperCase();

// Henter en liste fra serveren i spillet, eller bruker testdata i nettleseren.
function useLive<T>(name: string, demo: T[]): [T[] | null, (v: T[]) => void, () => void] {
  const live = useStore((s) => s.live);
  const fake = useLoading();
  const [list, setList] = useState<T[] | null>(live ? null : demo);
  const load = () => { if (live) fetchNui<T[] | false>(name).then((r) => setList(r || [])); };
  useEffect(load, [live]); // eslint-disable-line react-hooks/exhaustive-deps
  return [live ? list : fake ? null : list, setList, load];
}

/* ---------- Torget ---------- */
type Ad = { id: number; title: string; price: string; place: string; icon: string; cat: string; seller: string; number?: string; mine?: boolean; images: string[]; desc?: string };
const SHADES = ['#3a3e44', '#30343a', '#444950', '#2b2e33'];
const DEMO_ADS: Ad[] = listings.map((l, i) => ({ id: i + 1, ...l, seller: (l as { seller?: string }).seller ?? 'Jonas H.', images: (l as { images?: string[] }).images ?? [], mine: (l as { seller?: string }).seller === me.name }));

export function Torget() {
  const { live, ask, showToast } = useStore();
  const [cat, setCat] = useState('Alle');
  const [q, setQ] = useState('');
  const [ads, setAds, reload] = useLive<Ad>('getAds', DEMO_ADS);
  const [ad, setAd] = useState<Ad | null>(null);
  const [newAd, setNewAd] = useState(false);
  const list = ads ?? [];
  const remove = (a: Ad, sold: boolean) => {
    setAds(list.filter((x) => x.id !== a.id));
    setAd(null);
    if (live) fetchNui(sold ? 'soldAd' : 'deleteAd', { id: a.id });
    if (sold) showToast('Annonsen er merket som solgt');
  };
  if (newAd) return <NewAd onCancel={() => setNewAd(false)} onPublish={(a) => { setAds([a, ...list]); setNewAd(false); if (live) reload(); }} />;
  if (ad) return (
    <div className="page">
      <div className="center" style={{ height: 300, background: bgOf(ad.images[0]) ?? 'var(--raised)', flex: 'none', position: 'relative' }}>
        {!ad.images.length && <Icon i={ICON[ad.icon as 'car'] ?? I.faWrench} size={60} color="var(--tm)" />}
        <button className="back" style={{ position: 'absolute', left: 16, top: 54, background: 'rgba(0,0,0,.4)', color: '#fff' }} onClick={() => setAd(null)}><Icon i={I.faChevronLeft} /></button>
      </div>
      <div className="scroll col gap10" style={{ paddingTop: 16 }}>
        <span style={{ fontSize: 28, fontWeight: 800, color: 'var(--app)' }}>{ad.price}</span>
        <span style={{ fontSize: 19, fontWeight: 700 }}>{ad.title}</span>
        <span className="t-small">{ad.place ? `${ad.place} · ` : ''}{ad.cat}</span>
        {ad.desc && <span className="t-body" style={{ marginTop: 4 }}>{ad.desc}</span>}
        {ad.images.length > 1 && (
          <div className="row gap6">{ad.images.slice(1).map((src, i) => <div key={i} style={{ width: 90, height: 90, borderRadius: 8, background: bgOf(src) }} />)}</div>
        )}
        <div className="list-card" style={{ borderRadius: 10, marginTop: 6 }}>
          <div className="avatar" style={{ width: 40, height: 40 }}>{initialsOf(ad.seller)}</div>
          <div className="col fill"><span className="t-name">{ad.seller}</span><span className="t-small">Selger</span></div>
        </div>
      </div>
      {ad.mine ? (
        <div className="row gap10" style={{ padding: '8px 16px 44px' }}>
          <button className="btn grey" onClick={() => ask('Slette annonsen?', () => remove(ad, false), 'Slett', ad.title)}><Icon i={I.faTrash} size={13} />Slett</button>
          <button className="btn primary" onClick={() => remove(ad, true)}><Icon i={I.faCheck} size={13} />Merk som solgt</button>
        </div>
      ) : (
        <div style={{ padding: '8px 16px 44px' }}>
          <button className="btn primary" onClick={() => { useStore.setState({ msgIntent: { to: ad.seller, number: ad.number, ad: { title: ad.title, price: ad.price, place: ad.place } } }); useStore.getState().open('meldinger'); }}><Icon i={I.faComment} size={14} />Send melding</button>
        </div>
      )}
    </div>
  );
  const shown = list.filter((l) => (cat === 'Alle' || l.cat === cat || (cat === 'Mine' && l.mine)) && l.title.toLowerCase().includes(q.toLowerCase()));
  return (
    <div className="page">
      <div className="pad-top" />
      <PageTitle title="Torget" count={`${list.length} annonser`} onPlus={() => setNewAd(true)} />
      <div className="col gap10" style={{ padding: '0 16px 12px' }}>
        <Search placeholder="Søk på Torget" value={q} onChange={setQ} />
        <div className="row gap6">{['Alle', 'Kjøretøy', 'Eiendom', 'Ting', 'Mine'].map((c) => <button key={c} className={`chip${cat === c ? ' on' : ''}`} onClick={() => setCat(c)}>{c}</button>)}</div>
      </div>
      <div className="scroll" style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8, alignContent: 'start' }}>
        {!ads ? Array.from({ length: 4 }, (_, i) => (
          <div key={i} className="card col" style={{ overflow: 'hidden' }}>
            <div className="skel" style={{ height: 100, borderRadius: 0 }} />
            <div className="col gap6" style={{ padding: '10px' }}><div className="skel" style={{ width: '50%', height: 12 }} /><div className="skel" style={{ width: '80%', height: 10 }} /></div>
          </div>
        )) : shown.map((l) => (
          <button key={l.id} className="card col" style={{ overflow: 'hidden', textAlign: 'left' }} onClick={() => setAd(l)}>
            <div className="center" style={{ height: 100, background: bgOf(l.images[0]) ?? 'var(--raised)' }}>
              {!l.images.length && <Icon i={ICON[l.icon as 'car'] ?? I.faWrench} size={28} color="var(--tm)" />}
            </div>
            <div className="col" style={{ padding: '9px 10px' }}><span className="t-btn">{l.price}</span><span className="t-small ellip" style={{ color: 'var(--tp)' }}>{l.title}</span><span className="t-small muted ellip">{l.place}</span></div>
          </button>
        ))}
      </div>
      {ads && shown.length === 0 && <div className="t-small" style={{ position: 'absolute', top: 320, left: 0, right: 0, textAlign: 'center' }}>Ingen annonser</div>}
    </div>
  );
}

function NewAd({ onCancel, onPublish }: { onCancel: () => void; onPublish: (a: Ad) => void }) {
  const { photos, showToast, live } = useStore();
  const [images, setImages] = useState<string[]>([]);
  const [pick, setPick] = useState(false);
  const [cam, setCam] = useState(false);
  const [title, setTitle] = useState('');
  const [cat, setCat] = useState('Kjøretøy');
  const [price, setPrice] = useState('');
  const [desc, setDesc] = useState('');
  const [busy, setBusy] = useState(false);
  const ok = title.trim() && price;
  const add = (bg: string) => { setImages([...images, bg].slice(0, 3)); setPick(false); };
  const publish = async () => {
    if (!ok || busy) return;
    const icon = cat === 'Kjøretøy' ? 'car' : cat === 'Eiendom' ? 'house' : 'wrench';
    if (!live) {
      onPublish({ id: Date.now(), title, cat, desc, images, price: `${Number(price).toLocaleString('nb-NO')} kr`, place: 'Grünerløkka', icon, seller: me.name, mine: true });
      return showToast('Annonsen er publisert');
    }
    setBusy(true);
    const res = await fetchNui<Ad | { error: string } | false>('publishAd', { title, cat, price: Number(price), desc, images });
    setBusy(false);
    if (!res || 'error' in res) return showToast(res && 'error' in res ? (res.error === 'fullt' ? 'Du har nådd grensen for aktive annonser' : 'Vent litt før du legger ut flere') : 'Kunne ikke publisere annonsen');
    onPublish(res);
    showToast('Annonsen er publisert');
  };
  const choices = live ? photos.map((p) => p.src) : [...photos.map((p) => p.src), ...SHADES, ...SHADES];
  return (
    <div className="page">
      <Spacer h={50} />
      <div className="row" style={{ height: 48, padding: '0 18px', justifyContent: 'space-between', flex: 'none' }}>
        <button className="sec" onClick={onCancel}>Avbryt</button><span className="t-btn">Ny annonse</span>
        <button style={{ color: 'var(--app)', fontWeight: 600, opacity: ok && !busy ? 1 : 0.4 }} onClick={publish}>Publiser</button>
      </div>
      <div className="scroll col gap12" style={{ paddingTop: 10 }}>
        <div className="row gap8">
          {images.map((bg, i) => (
            <div key={i} style={{ width: 104, height: 104, borderRadius: 10, background: bgOf(bg), position: 'relative', flex: 'none' }}>
              <button aria-label="Fjern bilde" className="center" onClick={() => setImages(images.filter((_, k) => k !== i))}
                style={{ position: 'absolute', top: 6, right: 6, width: 24, height: 24, borderRadius: 12, background: 'rgba(0,0,0,.55)', color: '#fff' }}><Icon i={I.faXmark} size={10} /></button>
            </div>
          ))}
          {images.length < 3 && (
            <button className="col center gap6 card" style={{ width: 104, height: 104, background: 'var(--raised)', flex: 'none' }} onClick={() => setPick(true)}>
              <Icon i={I.faCamera} size={20} color="var(--ts)" /><span style={{ fontSize: 10 }} className="sec">Legg til bilde</span>
            </button>
          )}
        </div>
        <div><div className="field-label">Tittel</div><input className="field" placeholder="Hva selger du?" value={title} onChange={(e) => setTitle(e.target.value.slice(0, 60))} /></div>
        <div><div className="field-label">Kategori</div>
          <div className="row gap6">{['Kjøretøy', 'Eiendom', 'Ting'].map((c) => <button key={c} className={`chip${cat === c ? ' on' : ''}`} onClick={() => setCat(c)}>{c}</button>)}</div>
        </div>
        <div><div className="field-label">Pris</div><input className="field" inputMode="numeric" placeholder="0" value={price} onChange={(e) => setPrice(e.target.value.replace(/\D/g, '').slice(0, 9))} /></div>
        <div><div className="field-label">Beskrivelse</div><textarea className="field" style={{ height: 90, padding: 12, resize: 'none' }} placeholder="Tilstand, km og utstyr" value={desc} onChange={(e) => setDesc(e.target.value.slice(0, 600))} /></div>
      </div>
      <Sheet open={pick} title="Legg til bilde" onClose={() => setPick(false)}>
        <SheetRow icon={I.faCamera} title="Ta bilde" onClick={() => { setPick(false); setTimeout(() => setCam(true), 200); }} />
        {choices.length > 0 && <>
          <div className="t-label" style={{ alignSelf: 'flex-start', marginTop: 6 }}>Fra Bilder</div>
          <div data-noswipe style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: 4, width: '100%', maxHeight: 300, overflowY: 'auto' }}>
            {choices.map((bg, i) => <button key={i} aria-label="Velg bilde" onClick={() => add(bg)} style={{ aspectRatio: '1', borderRadius: 6, background: bgOf(bg) }} />)}
          </div>
        </>}
      </Sheet>
      <CameraSheet open={cam} onClose={() => setCam(false)} onShot={add} />
    </div>
  );
}

/* ---------- Garasje ---------- */
type Veh = { plate: string; name: string; state: string; loc: string; fuel: number; engine: number; body: number };
const GPS_ERR: Record<string, string> = { finner_ikke: 'Finner ikke bilen akkurat nå', ukjent_sted: 'Vet ikke hvor garasjen er' };

export function Garasje() {
  const [f, setF] = useState('Alle');
  const { showToast, live } = useStore();
  const [list] = useLive<Veh>('getVehicles', vehicles as Veh[]);
  const gps = async (v: Veh) => {
    if (!live) return showToast('GPS satt');
    const res = await fetchNui<boolean | string>('garageWaypoint', { plate: v.plate });
    showToast(res === true ? 'GPS satt' : (typeof res === 'string' && GPS_ERR[res]) || 'Kunne ikke sette GPS');
  };
  return (
    <div className="page">
      <div className="pad-top" />
      <PageTitle title="Garasje" count={`${list?.length ?? 0} kjøretøy`} />
      <div className="row gap6" style={{ padding: '0 16px 12px' }}>{['Alle', 'I garasjen', 'Ute', 'Beslaglagt'].map((c) => <button key={c} className={`chip${f === c ? ' on' : ''}`} onClick={() => setF(c)}>{c}</button>)}</div>
      <div className="scroll col gap6">
        {!list ? <SkeletonList rows={4} height={92} /> : list.filter((v) => f === 'Alle' || v.state === f).map((v) => (
          <button key={v.plate} className="card col gap10" style={{ padding: '12px 14px', textAlign: 'left' }} onClick={() => gps(v)}>
            <div className="row gap12">
              <div className="icon-box" style={{ width: 38, height: 38 }}><Icon i={I.faCarSide} size={17} /></div>
              <div className="col fill" style={{ minWidth: 0 }}><span className="t-name ellip">{v.name}</span><span className="t-small ellip">{v.plate} · {v.loc}</span></div>
              <span className="t-small" style={{ color: v.state === 'Beslaglagt' ? 'var(--danger-text)' : undefined }}>{v.state}</span>
            </div>
            <div className="row gap10">
              {([['Drivstoff', v.fuel], ['Motor', v.engine], ['Karosseri', v.body]] as const).map(([l, n]) => (
                <div key={l} className="col fill gap4">
                  <span className="muted" style={{ fontSize: 10 }}>{l} {n} %</span>
                  <span style={{ height: 4, borderRadius: 2, background: 'var(--raised)', position: 'relative' }}><span style={{ position: 'absolute', inset: 0, width: `${n}%`, borderRadius: 2, background: n < 30 ? 'var(--danger)' : 'var(--ts)' }} /></span>
                </div>
              ))}
            </div>
          </button>
        ))}
        {list && list.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Du eier ingen kjøretøy</div>}
      </div>
    </div>
  );
}

/* ---------- Eiendom ---------- */
type Prop = { id: number; name: string; addr: string; type: string; state: string; gps?: boolean };

export function Eiendom() {
  const { showToast, live } = useStore();
  const [list] = useLive<Prop>('getProperties', properties.map((p, i) => ({ id: i + 1, ...p, gps: true })));
  const gps = async (p: Prop) => {
    if (!live) return showToast('GPS satt');
    const ok = await fetchNui<boolean>('propertyWaypoint', { id: p.id });
    showToast(ok === true ? 'GPS satt' : 'Kunne ikke sette GPS');
  };
  return (
    <div className="page">
      <div className="pad-top" />
      <PageTitle title="Eiendom" count={`${list?.length ?? 0} eiendommer`} />
      <div className="scroll col gap8">
        {!list ? <SkeletonList rows={3} height={180} avatar={false} /> : list.map((p) => (
          <div key={p.id} className="card col" style={{ overflow: 'hidden' }}>
            <div className="center" style={{ height: 120, background: 'var(--raised)' }}><Icon i={I.faHouse} size={34} color="var(--tm)" /></div>
            <div className="col gap10" style={{ padding: '12px 14px' }}>
              <div className="col"><span className="t-name">{p.name}</span><span className="t-small">{p.addr}</span></div>
              <div className="row gap6">
                <span className="chip on" style={{ padding: '4px 9px', fontSize: 11 }}>{p.type}</span>
                <span className="chip on" style={{ padding: '4px 9px', fontSize: 11 }}>{p.state}</span>
                <span className="fill" />
                {p.gps !== false && <button className="row gap6 chip on" style={{ padding: '6px 12px', fontSize: 11 }} onClick={() => gps(p)}><Icon i={I.faLocationDot} size={11} color="var(--acc)" />Sett GPS</button>}
              </div>
            </div>
          </div>
        ))}
        {list && list.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Du har ingen eiendommer</div>}
      </div>
    </div>
  );
}
