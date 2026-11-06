import { AnimatePresence, motion } from 'framer-motion';
import { useEffect, useRef, useState } from 'react';
import { startGameView, type GameView } from '../gameview';
import * as I from '../icons';
import { fetchNui, onNui } from '../nui';
import { useStore } from '../store';
import { bgOf, Icon, Sheet, SheetRow } from './index';
import { Swipe } from './swipe';

const SAMPLES = ['#3a3e44', '#30343a', '#444950', '#2b2e33', '#3f434a', '#353940'];

export type CamKey = 'shoot' | 'flash' | 'prev' | 'next' | 'selfie' | 'rear' | 'hide' | 'focus';

// Kameraet i spillet: åpnes når søkeren vises og telefonen er låst opp, lukkes når den forsvinner.
// Tastene (Enter, E, piltaster) kommer fra Lua som «cameraKey». viewKey: når lerretet flytter seg (stående ↔
// fullskjerm) startes bare spillbildet på nytt, ikke selve kameraet.
export function useCamera(aspect: number, filter: number, onKey?: (k: CamKey) => void, viewKey?: unknown, paused = false) {
  const live = useStore((s) => s.live);
  const on = useStore((s) => s.visible && s.stage === 'unlocked');
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const view = useRef<GameView | null>(null);
  const aspectRef = useRef(aspect);
  aspectRef.current = aspect;
  const keyRef = useRef(onKey);
  keyRef.current = onKey;
  const filterRef = useRef(filter);
  filterRef.current = filter;
  const pausedRef = useRef(paused);
  pausedRef.current = paused;

  useEffect(() => {
    if (!live || !on) return;
    fetchNui('cameraOpen');
    const off = onNui('cameraKey', (k: CamKey) => keyRef.current?.(k));
    return () => { off(); fetchNui('cameraClose'); };
  }, [live, on]);

  useEffect(() => {
    if (!live || !on) return;
    const v = canvasRef.current ? startGameView(canvasRef.current, () => aspectRef.current) : null;
    v?.setFilter(filterRef.current);
    v?.setPaused(pausedRef.current);
    v?.setHiRes(viewKey === true);
    view.current = v;
    return () => { v?.stop(); view.current = null; };
  }, [live, on, viewKey]);

  useEffect(() => { view.current?.setPaused(paused); }, [paused]);

  useEffect(() => { view.current?.setFilter(filter); }, [filter]);

  // Med blits lyser telefonen litt før bildet tas, så lyset kommer med.
  const capture = async (flash: boolean) => {
    if (!live) return null;
    if (flash) await fetchNui('cameraFlash');
    return view.current ? view.current.capture() : null;
  };
  return { canvasRef, live, capture };
}

// Søkeren: spillbildet i spillet, en enkel bysilhuett i nettleseren.
export const Finder = ({ live, canvasRef, cssFilter }: { live: boolean; canvasRef: React.RefObject<HTMLCanvasElement>; cssFilter?: string }) => live
  ? <canvas ref={canvasRef} style={{ position: 'absolute', inset: 0, width: '100%', height: '100%', display: 'block' }} />
  : (
    <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(180deg,#5c6470,#2a2d31)', filter: cssFilter }}>
      {[[0.05, 0.45, 0.18], [0.25, 0.3, 0.2], [0.47, 0.52, 0.16], [0.66, 0.36, 0.14], [0.82, 0.5, 0.2]].map(([x, h, w], i) => <div key={i} style={{ position: 'absolute', left: `${x * 100}%`, bottom: 0, width: `${w * 100}%`, height: `${h * 100}%`, background: 'rgba(30,33,37,.9)' }} />)}
    </div>
  );

export const Grid = () => <>
  {[33.3, 66.6].map((p) => <div key={'v' + p} style={{ position: 'absolute', left: `${p}%`, top: 0, bottom: 0, width: 1, background: 'rgba(255,255,255,.3)' }} />)}
  {[33.3, 66.6].map((p) => <div key={'h' + p} style={{ position: 'absolute', top: `${p}%`, left: 0, right: 0, height: 1, background: 'rgba(255,255,255,.3)' }} />)}
</>;

export const Spinner = ({ size = 18 }: { size?: number }) => (
  <motion.span animate={{ rotate: 360 }} transition={{ repeat: Infinity, duration: 0.8, ease: 'linear' }}
    style={{ display: 'block', width: size, height: size, borderRadius: '50%', border: '2px solid rgba(255,255,255,.25)', borderTopColor: '#fff' }} />
);

// Velg bilde: ta et nytt (kameraet åpnes i appen) eller velg fra Bilder.
export const PhotoPicker = ({ open, title, onClose, onPick, onRemove }: { open: boolean; title: string; onClose: () => void; onPick: (photo: string) => void; onRemove?: () => void }) => {
  const { photos, live, photosLoaded, loadPhotos } = useStore();
  const [cam, setCam] = useState(false);
  useEffect(() => { if (open && live && !photosLoaded) loadPhotos(); }, [open, live, photosLoaded, loadPhotos]);
  const list = live ? photos.map((p) => p.src) : [...photos.map((p) => p.src), ...SAMPLES];
  return (
    <>
      <Sheet open={open} title={title} onClose={onClose}>
        <SheetRow icon={I.faCamera} title="Ta bilde" onClick={() => { onClose(); setTimeout(() => setCam(true), 200); }} />
        {list.length > 0 ? (
          <div data-noswipe style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: 4, width: '100%', maxHeight: 300, overflowY: 'auto' }}>
            {list.map((src, i) => (
              <button key={i} aria-label="Velg bilde" onClick={() => { onPick(src); onClose(); }} style={{ aspectRatio: '1', borderRadius: 6, background: bgOf(src) }} />
            ))}
          </div>
        ) : <div className="t-small" style={{ padding: '6px 0' }}>Ingen bilder</div>}
        {onRemove && <SheetRow icon={I.faTrash} title="Fjern bilde" danger onClick={() => { onRemove(); onClose(); }} />}
      </Sheet>
      <CameraSheet open={cam} onClose={() => setCam(false)} onShot={onPick} />
    </>
  );
};

// Kameraet åpnes som et ark inne i appen du står i – du forlater aldri appen.
export const CameraSheet = ({ open, onClose, onShot }: { open: boolean; onClose: () => void; onShot: (photo: string) => void }) => (
  <AnimatePresence>
    {open && (
      <>
        <motion.div className="dim" style={{ zIndex: 80 }} onClick={onClose} initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} />
        <motion.div initial={{ y: '100%' }} animate={{ y: 0 }} exit={{ y: '100%' }} transition={{ type: 'spring', damping: 30, stiffness: 320 }}
          style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 700, zIndex: 81 }}>
          <Swipe axis="y" dirs={['down']} threshold={90} onSwipe={onClose}
            style={{ position: 'relative', height: '100%', background: '#000', color: '#fff', borderRadius: '26px 26px 0 0', overflow: 'hidden' }}>
            <CameraBody onClose={onClose} onShot={onShot} />
          </Swipe>
        </motion.div>
      </>
    )}
  </AnimatePresence>
);

const CameraBody = ({ onClose, onShot }: { onClose: () => void; onShot: (photo: string) => void }) => {
  const savePhoto = useStore((s) => s.savePhoto);
  const [flash, setFlash] = useState(false);
  const [grid, setGrid] = useState(true);
  const [bolt, setBolt] = useState(false);
  const [busy, setBusy] = useState(false);
  const busyRef = useRef(false);
  const shoot = async () => {
    if (busyRef.current) return;
    busyRef.current = true;
    setBusy(true);
    const blob = await capture(bolt);
    setFlash(true);
    window.setTimeout(() => setFlash(false), 160);
    const photo = await savePhoto(blob);
    busyRef.current = false;
    setBusy(false);
    if (photo) { onShot(photo.src); onClose(); }
  };
  const { canvasRef, live, capture } = useCamera(376 / 470, 0, (k) => {
    if (k === 'shoot') shoot();
    else if (k === 'flash') setBolt((b) => !b);
  });
  return (
    <>
      <div style={{ position: 'absolute', left: 168, top: 10, width: 40, height: 5, borderRadius: 3, background: 'rgba(255,255,255,.3)' }} />
      <button aria-label="Lukk kamera" className="center" onClick={onClose} style={{ position: 'absolute', left: 16, top: 14, width: 34, height: 34, borderRadius: 17, background: '#2d3035', zIndex: 2 }}><Icon i={I.faXmark} size={13} /></button>
      <div className="row" style={{ position: 'absolute', right: 16, top: 16, gap: 4, padding: 4, borderRadius: 20, background: 'rgba(28,30,33,.92)', zIndex: 2 }}>
        <button aria-label="Blits" className="center" onClick={() => setBolt(!bolt)} style={{ width: 30, height: 30, borderRadius: 15, background: bolt ? '#00b4c8' : 'transparent', color: bolt ? '#031417' : '#fff' }}><Icon i={I.faBolt} size={12} /></button>
        <button aria-label="Rutenett" className="center" onClick={() => setGrid(!grid)} style={{ width: 30, height: 30, borderRadius: 15, background: grid ? '#00b4c8' : 'transparent', color: grid ? '#031417' : '#fff' }}><Icon i={I.faTableCells} size={12} /></button>
      </div>
      <div style={{ position: 'absolute', top: 56, left: 0, right: 0, height: 470, overflow: 'hidden' }}>
        <Finder live={live} canvasRef={canvasRef} />
        {grid && <Grid />}
        <AnimatePresence>{flash && <motion.div initial={{ opacity: 1 }} animate={{ opacity: 0 }} exit={{ opacity: 0 }} style={{ position: 'absolute', inset: 0, background: '#fff' }} />}</AnimatePresence>
      </div>
      <motion.button aria-label="Ta bilde" className="center" whileTap={{ scale: 0.9 }} onClick={shoot} style={{ position: 'absolute', left: 154, top: 566, width: 68, height: 68, borderRadius: 34, background: busy ? '#9aa0a6' : '#fff', boxShadow: '0 0 0 4px rgba(255,255,255,.35)' }}>
        {busy && <Spinner size={24} />}
      </motion.button>
      <button aria-label="Snu kamera" className="center" onClick={() => fetchNui('cameraFlip')} style={{ position: 'absolute', left: 270, top: 579, width: 42, height: 42, borderRadius: 21, background: '#2d3035' }}><Icon i={I.faRotate} size={15} /></button>
    </>
  );
};
