import { create } from 'zustand';
import { fetchNui, isBrowser } from './nui';
import { usable } from './apps/meta';
import { businesses as seedBusinesses, contacts as seedContacts, type Business, type Contact } from './data';

export type Theme = 'dark' | 'light';
export type Wallpaper = 'Grafitt' | 'Skifer' | 'Natt' | 'Linjer' | 'Prikker' | 'Bølger' | 'Ensfarget' | 'Egen';
export type Notif = { id: number; app: string; title: string; body: string; when: string };
// Kortet som faller ned øverst (melding eller bank). Samtalekort utledes fra call.
export type Banner = { kind: 'notif' | 'bank'; app: string; title: string; body: string };
// voicemail: anropet ble ikke besvart, og du kan legge igjen en beskjed til vmNumber.
export type CallState = { id?: number; status: 'none' | 'incoming' | 'outgoing' | 'active' | 'voicemail'; names: string[]; numbers?: string[]; started: number; speaker: boolean; muted: boolean; held: boolean; minimized: boolean; vmNumber?: string };
export type CustomWallpaper = { src: string; zoom: number; x: number; y: number; text: 'auto' | 'light' | 'dark'; autoDark: boolean };
export type MsgIntent = { to: string; number?: string; ad?: { title: string; price: string; place: string } };
// src er en Fivemanage-lenke i spillet, og en farge/gradient i nettleseren.
export type Photo = { id: number; src: string; fav: boolean; ts: number; place?: string };

type State = {
  stage: 'boot' | 'welcome' | 'setup' | 'ready' | 'lock' | 'pin' | 'unlocked';
  setupFlow: boolean; // første oppstart: utseende → PIN
  theme: Theme;
  wallpaper: Wallpaper;
  customWallpaper: CustomWallpaper | null;
  pinEnabled: boolean;
  pinSetup: boolean;
  pin: string;
  app: string | null;
  pendingApp: string | null;
  msgIntent: MsgIntent | null;
  control: boolean;
  silent: boolean;
  dnd: boolean;
  ringtone: 'ifruit' | 'bord' | 'gammel' | 'vibrer';
  notifSound: 'standard' | 'michael' | 'trevor' | 'franklin' | 'ingen';
  hiddenNumber: boolean;
  myName: string;
  myNumber: string;
  serial: string;
  live: boolean; // data kommer fra serveren (i spillet)
  coverage: boolean;
  myPhoto: string | null;
  torch: boolean;
  volume: { ring: number; notif: number; media: number };
  installed: string[];
  photos: Photo[];
  landscape: boolean; // kameraet holdes sidelengs
  photosLoaded: boolean;
  uploads: number; // bilder som lastes opp akkurat nå
  notifications: Notif[];
  contacts: Contact[];
  businesses: Business[];
  banner: Banner | null;
  call: CallState;
  toast: string | null;
  confirm: { title: string; body?: string; yes: string; onYes: () => void } | null;
  volumeHud: number;
  visible: boolean;
  peek: boolean;
  set: (p: Partial<State>) => void;
  ask: (title: string, onYes: () => void, yes?: string, body?: string) => void;
  changeVolume: (d: number) => void;
  open: (app: string | null) => void;
  openFromNotif: (app: string) => void;
  notify: (n: Omit<Notif, 'id' | 'when'>, kind?: Banner['kind']) => void;
  dismiss: (id: number) => void;
  clearNotifications: () => void;
  showToast: (t: string) => void;
  loadContacts: () => Promise<void>;
  loadPhotos: () => Promise<void>;
  savePhoto: (blob: Blob | null) => Promise<Photo | null>;
  contactName: (number: string) => string | undefined;
  startCall: (names: string[], targets?: string[]) => void;
  incoming: (name: string, callId?: number) => void;
  answer: () => void;
  endCall: () => void;
  callControl: (key: 'mute' | 'speaker' | 'hold', value: boolean) => void;
  addToCall: (name: string, target: string) => void;
  callUpdate: (d: { callId: number; status: 'active' | 'outgoing'; started?: number; elapsed?: number; names: string[] }) => void;
  callEnded: (d: { callId: number; reason: string; voicemail?: { number: string } }) => void;
  close: () => void;
};

let nid = 10;
const SHOT = 'linear-gradient(180deg,#6b7480,#2a2d31)';
const GREYS = ['#3a3e44', '#30343a', '#444950', '#2b2e33', '#3f434a', '#353940'];
const now = () => Math.floor(Date.now() / 1000);
// Testbilder i nettleseren. I spillet kommer bildene fra serveren.
const seedPhotos: Photo[] = [
  { id: 2, src: 'linear-gradient(180deg,#ffb070,#5a2350)', fav: true, ts: now() - 3600, place: 'Karl Johans gate' },
  { id: 1, src: 'linear-gradient(180deg,#7cc4ff,#1a4a9c)', fav: false, ts: now() - 7200, place: 'Aker Brygge' },
  ...Array.from({ length: 15 }, (_, i) => ({ id: -i - 1, src: GREYS[i % 6], fav: i % 5 === 1, ts: now() - (i < 4 ? 9000 : 90000) - i * 600, place: i % 2 ? 'Grünerløkka' : 'Grønland' })),
];
const digits = (n: string) => n.replace(/\D/g, '');
const initialsOf = (n: string) => n.split(' ').map((w) => w[0] ?? '').join('').slice(0, 2).toUpperCase();
const CALL_ERRORS: Record<string, string> = {
  ingen_svar: 'Ingen svar', avvist: 'Opptatt', opptatt: 'Du er allerede i en samtale', stengt: 'Bedriften er stengt nå', feil: 'Kunne ikke ringe',
  for_mange: 'Du har ringt mange ganger nå. Vent litt.',
  nod_varslet: 'Ingen svarte. Nødetaten vet hvor du er.',
};
let unreachableTimer: number | undefined;
// Lyder i samtaler (fra lb-phone, ligger i web/public/lyd). Kun den som ringer hører dem.
let clip: HTMLAudioElement | undefined;
const playClip = (src: string, onEnd: () => void) => {
  clip?.pause();
  const a = new Audio(src);
  a.volume = 0.7;
  clip = a;
  let done = false;
  const finish = () => { if (!done) { done = true; onEnd(); } };
  a.onended = () => window.setTimeout(finish, 500);
  a.onerror = () => window.setTimeout(finish, 2800);
  a.play().catch(() => window.setTimeout(finish, 2800));
  window.setTimeout(finish, 9000);
};
const stopClip = () => { clip?.pause(); clip = undefined; };
let bannerTimer: number | undefined;
let peekTimer: number | undefined;
const BANNER_MS = 4500; // så lenge varselet blir liggende
const CARD_OUT_MS = 450; // kortet glir helt opp før telefonen går ned igjen

export const useStore = create<State>((set, get) => {
  // Når telefonen er lukket: kortet går opp først, deretter senkes telefonen.
  const lowerPeek = () => {
    window.clearTimeout(peekTimer);
    peekTimer = window.setTimeout(() => {
      const st = get();
      if (!st.visible && !st.banner && st.call.status === 'none') set({ peek: false });
    }, CARD_OUT_MS);
  };
  return {
    stage: 'boot',
    setupFlow: false,
    theme: 'dark',
    wallpaper: 'Bølger',
    customWallpaper: null,
    pinEnabled: true,
    pinSetup: false,
    pin: '1234',
    app: null,
    pendingApp: null,
    msgIntent: null,
    control: false,
    silent: false,
    dnd: false,
    ringtone: 'ifruit',
    notifSound: 'standard',
    hiddenNumber: false,
    myName: 'Alex Nordby',
    myNumber: '41234567',
    serial: 'IFTEST12345',
    live: false,
    coverage: true,
    myPhoto: null,
    torch: false,
    volume: { ring: 0.7, notif: 0.5, media: 0.4 },
    photos: isBrowser ? seedPhotos : [],
    landscape: false,
    photosLoaded: isBrowser,
    uploads: 0,
    installed: ['mobilbank', 'lifeinvader', 'torget', 'garasje', 'eiendom'],
    notifications: [
      { id: 1, app: 'mobilbank', title: 'Kortkjøp', body: 'Du betalte 86 kr hos Rema 1000 Grünerløkka.', when: 'nå' },
      { id: 2, app: 'meldinger', title: 'Mia Berg', body: 'Er du på vei? Vi venter ved Karl Johan.', when: '12 min' },
      { id: 3, app: 'torget', title: 'Ny melding om Karin Sultan RS', body: 'Er bilen fortsatt til salgs?', when: '2 t' },
    ],
    contacts: seedContacts,
    businesses: seedBusinesses,
    banner: null,
    call: { status: 'none', names: [], started: 0, speaker: false, muted: false, held: false, minimized: false },
    toast: null,
    confirm: null,
    volumeHud: 0,
    visible: isBrowser,
    peek: false,
    set: (p) => set(p),
    ask: (title, onYes, yes = 'Slett', body) => set({ confirm: { title, body, yes, onYes } }),
    changeVolume: (d) => {
      const v = Math.min(1, Math.max(0, Math.round((get().volume.ring + d) * 10) / 10));
      set({ volume: { ...get().volume, ring: v }, silent: v === 0, volumeHud: Date.now() });
    },
    open: (app) => set({ app: app && usable(app, get().live) ? app : null, control: false, ...(app === 'kamera' ? {} : { landscape: false }) }),
    // Trykk på et varsel: rett inn i appen, men koden må tastes først hvis telefonen er låst.
    openFromNotif: (app) => {
      const s = get();
      set({ banner: null, control: false, visible: true, peek: false });
      if (s.stage === 'unlocked') { set({ app }); return; }
      if (s.stage === 'lock' || s.stage === 'pin') set(s.pinEnabled ? { stage: 'pin', pendingApp: app } : { stage: 'unlocked', app });
    },
    notify: (n, kind = 'notif') => {
      const item = { ...n, id: (n as { id?: number }).id ?? ++nid, when: 'nå' };
      set({ notifications: [item, ...get().notifications] });
      if (get().call.status !== 'none' || get().dnd) return;
      window.clearTimeout(peekTimer);
      set({ banner: { kind, app: n.app, title: n.title, body: n.body }, peek: !get().visible });
      window.clearTimeout(bannerTimer);
      bannerTimer = window.setTimeout(() => {
        set({ banner: null });
        lowerPeek();
      }, BANNER_MS);
    },
    dismiss: (id) => {
      set({ notifications: get().notifications.filter((n) => n.id !== id) });
      if (get().live) fetchNui('dismissNotification', { id });
    },
    clearNotifications: () => {
      set({ notifications: [] });
      if (get().live) fetchNui('clearNotifications');
    },
    showToast: (t) => {
      set({ toast: t });
      window.setTimeout(() => set({ toast: null }), 1800);
    },
    loadContacts: async () => {
      if (!get().live) return;
      const res = await fetchNui<{ contacts: Contact[]; businesses: Business[] } | false>('getContacts');
      if (!res) return;
      set({
        contacts: res.contacts.map((c) => ({ ...c, photo: c.photo ?? undefined, initials: initialsOf(c.name) })),
        businesses: res.businesses,
      });
    },
    loadPhotos: async () => {
      if (!get().live) return;
      const res = await fetchNui<Photo[] | false>('getPhotos');
      if (res) set({ photos: res, photosLoaded: true });
    },
    // Bildet lastes opp rett fra telefonen til Fivemanage med en engangsadresse fra serveren.
    savePhoto: async (blob) => {
      const st = get();
      if (!st.live) {
        const p: Photo = { id: Date.now(), src: SHOT, fav: false, ts: now(), place: 'Karl Johans gate' };
        set({ photos: [p, ...st.photos] });
        return p;
      }
      if (!blob) { st.showToast('Kunne ikke ta bildet'); return null; }
      set({ uploads: get().uploads + 1 });
      try {
        const url = await fetchNui<string | false>('photoUploadUrl');
        if (!url) throw new Error('adresse');
        const form = new FormData();
        form.append('file', blob, `ifruit-${Date.now()}.jpg`);
        const res = await fetch(url, { method: 'POST', body: form });
        const link = (await res.json())?.data?.url;
        if (typeof link !== 'string') throw new Error('svar');
        const saved = await fetchNui<Photo | { error: string } | false>('savePhoto', { url: link });
        if (!saved || 'error' in saved) {
          get().showToast(saved && 'error' in saved ? 'Bilder er fullt. Slett noen bilder først.' : 'Kunne ikke lagre bildet');
          return null;
        }
        set({ photos: [saved, ...get().photos.filter((p) => p.id !== saved.id)] });
        return saved;
      } catch {
        get().showToast('Kunne ikke laste opp bildet');
        return null;
      } finally {
        set({ uploads: Math.max(0, get().uploads - 1) });
      }
    },
    contactName: (number) => {
      const d = digits(number);
      return get().contacts.find((c) => digits(c.number) === d)?.name;
    },
    // Samtaler bytter aldri app: samtaleskjermen legger seg over det du holder på med.
    startCall: (names, targets) => {
      const st = get();
      const base = { ...st.call, id: undefined, names, numbers: targets, minimized: false, held: false, muted: false, speaker: false };
      if (!st.live) {
        set({ banner: null, call: { ...base, status: 'active', started: Date.now() } });
        return;
      }
      if (!targets?.length) return get().showToast('Fant ikke nummeret');
      window.clearTimeout(unreachableTimer);
      stopClip();
      set({ banner: null, call: { ...base, status: 'outgoing', started: 0 } });
      fetchNui<{ callId?: number; error?: string; ring?: number; beep?: number }>('startCall', { targets, hidden: st.hiddenNumber }).then((res) => {
        if (res?.callId) {
          if (get().call.status === 'outgoing') set({ call: { ...get().call, id: res.callId } });
          return;
        }
        // Ingen kan svare: opptattsignal i noen sekunder, så legges det på av seg selv.
        if (res?.error === 'ikke_naas') {
          const still = () => get().call.status === 'outgoing' && get().call.id === undefined;
          unreachableTimer = window.setTimeout(() => {
            if (!still()) return;
            playClip('lyd/opptatt.mp3', () => {});
            unreachableTimer = window.setTimeout(() => {
              stopClip();
              if (!still()) return;
              set({ call: { ...get().call, status: 'none', names: [], id: undefined } });
              lowerPeek();
            }, (res.beep ?? 4) * 1000);
          }, (res.ring ?? 0) * 1000);
          return;
        }
        set({ call: { ...get().call, status: 'none', names: [], id: undefined } });
        get().showToast(CALL_ERRORS[res?.error ?? ''] ?? 'Kunne ikke ringe');
      });
    },
    incoming: (name, callId) => {
      window.clearTimeout(peekTimer);
      set({ banner: null, call: { ...get().call, id: callId, status: 'incoming', names: [name], minimized: false }, peek: !get().visible });
    },
    answer: () => {
      set({ call: { ...get().call, status: 'active', started: Date.now(), minimized: false, speaker: false, muted: false, held: false }, visible: true, peek: false });
      fetchNui('answerCall', { callId: get().call.id });
    },
    endCall: () => {
      if (get().call.status === 'voicemail') {
        set({ call: { ...get().call, status: 'none', names: [], vmNumber: undefined, minimized: false } });
        lowerPeek();
        return;
      }
      const id = get().call.id;
      window.clearTimeout(unreachableTimer);
      stopClip();
      set({ call: { ...get().call, id: undefined, status: 'none', names: [], minimized: false } });
      lowerPeek();
      fetchNui('endCall', { callId: id });
    },
    callControl: (key, value) => {
      set({ call: { ...get().call, [key === 'hold' ? 'held' : key === 'mute' ? 'muted' : 'speaker']: value } });
      if (get().live) fetchNui('callControl', { callId: get().call.id, key, value });
    },
    addToCall: (name, target) => {
      if (!get().live) return set({ call: { ...get().call, names: [...get().call.names, name] } });
      fetchNui<boolean>('callAdd', { callId: get().call.id, target }).then((ok) => get().showToast(ok ? `Ringer ${name}` : `${name} svarer ikke`));
    },
    callUpdate: (d) => {
      const c = get().call;
      // elapsed (sekunder siden start) fra serveren: klokka på PC-en kan gå feil, så serverens tidspunkt brukes ikke direkte.
      const started = typeof d.elapsed === 'number' ? Date.now() - d.elapsed * 1000 : d.started ? d.started * 1000 : c.started;
      set({ call: { ...c, id: d.callId, status: d.status, names: d.names.length ? d.names : c.names, started } });
    },
    callEnded: (d) => {
      const c = get().call;
      if (c.status === 'none' || c.status === 'voicemail' || (c.id !== undefined && c.id !== d.callId)) return;
      // Ingen svar eller avvist: rett over i talepost (samme skjerm, navnet står).
      if (d.voicemail && c.status === 'outgoing') {
        set({ call: { ...c, id: undefined, status: 'voicemail', vmNumber: d.voicemail.number, minimized: false } });
        return;
      }
      set({ call: { ...c, id: undefined, status: 'none', names: [], minimized: false } });
      lowerPeek();
      const msg = CALL_ERRORS[d.reason];
      if (msg && c.status === 'outgoing') get().showToast(msg);
    },
    close: () => { set({ visible: false, peek: false, control: false }); fetchNui('close'); },
  };
});
