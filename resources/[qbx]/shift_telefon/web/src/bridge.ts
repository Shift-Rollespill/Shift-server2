// Kobler UI-en til Lua-klienten i spillet: data fra serveren inn i store, innstillinger tilbake ut.
// Gjør ingenting i nettleseren, der UI-en kjører på testdata.
import { fetchNui, isBrowser, onNui } from './nui';
import { useStore, type Notif } from './store';

type ServerNotif = { id: number; app: string; kind: string; title: string; body: string; ts: number };
type InitData = {
  number: string;
  serial: string;
  setupDone: boolean;
  pinEnabled: boolean;
  unlocked: boolean;
  settings: Record<string, any>;
  notifications: ServerNotif[];
  now?: number;
};

// Forskjellen mellom serverens klokke og klokka på PC-en (sekunder), så «5 min siden» blir riktig.
let skew = 0;

export const formatNumber = (n: string) => (n.length === 8 ? `${n.slice(0, 3)} ${n.slice(3, 5)} ${n.slice(5)}` : n);

const when = (ts: number) => {
  const diff = Math.max(0, Date.now() / 1000 + skew - ts);
  if (diff < 60) return 'nå';
  if (diff < 3600) return `${Math.floor(diff / 60)} min`;
  if (diff < 86400) return `${Math.floor(diff / 3600)} t`;
  return Math.floor(diff / 86400) === 1 ? 'I går' : `${Math.floor(diff / 86400)} d`;
};

const toNotif = (n: ServerNotif): Notif => ({ id: n.id, app: n.app, title: n.title, body: n.body, when: when(n.ts) });

// Innstillingene som lagres på telefonen. Endres en av dem, sendes alle etter en kort pause.
const PERSIST = ['theme', 'wallpaper', 'customWallpaper', 'myName', 'myPhoto', 'silent', 'dnd', 'hiddenNumber', 'volume', 'installed', 'ringtone', 'notifSound'] as const;
const snapshot = () => {
  const s = useStore.getState();
  return JSON.stringify({
    theme: s.theme, wallpaper: s.wallpaper, customWallpaper: s.customWallpaper ?? false, myName: s.myName,
    myPhoto: s.myPhoto ?? false, silent: s.silent, dnd: s.dnd, hiddenNumber: s.hiddenNumber, volume: s.volume, installed: s.installed,
    ringtone: s.ringtone, notifSound: s.notifSound,
  });
};
let lastSent = '';
let saveTimer: number | undefined;

if (!isBrowser) {
  onNui('init', (d: InitData) => {
    const st = useStore.getState();
    const s = d.settings ?? {};
    if (typeof d.now === 'number') skew = d.now - Date.now() / 1000;
    const samePhone = st.myNumber === d.number;
    const inSetup = ['boot', 'welcome', 'setup', 'pin'].includes(st.stage) && st.setupFlow;
    useStore.setState({
      live: true,
      myNumber: d.number,
      serial: d.serial,
      theme: s.theme ?? 'dark',
      wallpaper: s.wallpaper ?? 'Bølger',
      customWallpaper: s.customWallpaper ?? null,
      myName: s.myName || 'Ukjent',
      myPhoto: s.myPhoto ?? null,
      silent: !!s.silent,
      dnd: !!s.dnd,
      ringtone: s.ringtone ?? 'ifruit',
      notifSound: s.notifSound ?? 'standard',
      hiddenNumber: !!s.hiddenNumber,
      volume: s.volume ?? st.volume,
      installed: s.installed ?? st.installed,
      pinEnabled: d.pinEnabled,
      notifications: (d.notifications ?? []).map(toNotif),
      ...(samePhone ? {} : { app: null, control: false, pendingApp: null, photos: [], photosLoaded: false }),
      // Ny telefon: oppstart. Midt i oppsettet: fortsett der du var. Ellers: låseskjermen.
      ...(!d.setupDone ? (samePhone && inSetup ? {} : { stage: 'boot', setupFlow: false }) : { stage: 'lock', control: false }),
    });
    lastSent = snapshot();
  });

  onNui('coverage', (covered: boolean) => useStore.setState({ coverage: covered !== false }));

  useStore.subscribe((s, prev) => {
    if (!s.live || PERSIST.every((k) => s[k] === prev[k])) return;
    window.clearTimeout(saveTimer);
    saveTimer = window.setTimeout(() => {
      const next = snapshot();
      if (next === lastSent) return;
      lastSent = next;
      fetchNui('saveSettings', JSON.parse(next));
    }, 600);
  });

  // Mens du skriver i et felt skal tastene ikke styre karakteren (eller ox_inventory sine hurtigtaster).
  const isField = (el: EventTarget | null) => el instanceof HTMLElement && (el.tagName === 'INPUT' || el.tagName === 'TEXTAREA' || el.isContentEditable);
  document.addEventListener('focusin', (e) => { if (isField(e.target)) fetchNui('inputFocus', { focused: true }); });
  document.addEventListener('focusout', (e) => { if (isField(e.target) && !isField(e.relatedTarget)) fetchNui('inputFocus', { focused: false }); });
}
