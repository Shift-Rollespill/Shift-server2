// Testdata for nettleser-forhåndsvisning. I spillet kommer alt fra serveren.
export const me = { name: 'Alex Nordby', handle: '@alexn', number: '412 34 567', initials: 'AN' };

export type Contact = { id: number; name: string; number: string; initials: string; fav?: boolean; blocked?: boolean; photo?: string; note?: string };
export const contacts: Contact[] = [
  { id: 1, name: 'Amir K.', number: '938 55 120', initials: 'AK' },
  { id: 2, name: 'Alleria Webb', number: '178 05 197', initials: 'AW' },
  { id: 3, name: 'Emma V.', number: '471 02 884', initials: 'EV' },
  { id: 4, name: 'Jonas H.', number: '455 19 302', initials: 'JH' },
  { id: 5, name: 'Julie L.', number: '902 77 415', initials: 'JL' },
  { id: 6, name: 'Mia Berg', number: '412 34 567', initials: 'MB', fav: true, note: 'Jobber på Ullevål. Har bil til salgs.',
    photo: 'linear-gradient(180deg,#d99e7a,#5a3833)' },
  { id: 7, name: 'Oslo Bilpleie', number: '401 22 310', initials: 'OB' },
  { id: 8, name: 'Sander R.', number: '936 11 802', initials: 'SR' },
];

export type Business = { name: string; category: string; open: boolean; icon: string ; job?: string; number?: string };
export const businesses: Business[] = [
  { name: 'Oslo Bilpleie', category: 'Verksted', open: true, icon: 'wrench' },
  { name: 'Ullevål sykehus', category: 'Sykehus', open: true, icon: 'info' },
  { name: 'Oslo politidistrikt', category: 'Nødetat', open: true, icon: 'shield' },
  { name: 'Oslo Taxi', category: 'Taxi', open: true, icon: 'car' },
  { name: 'Rema 1000 Grünerløkka', category: 'Butikk', open: false, icon: 'store' },
];

export type Call = { name: string; kind: 'inn' | 'ut' | 'tapt'; detail: string; when: string; group?: number };
export const calls: Call[] = [
  { name: 'Mia Berg', kind: 'inn', detail: '4 min', when: '2 min siden' },
  { name: 'Jonas H.', kind: 'tapt', detail: '', when: '18 min siden' },
  { name: 'Oslo Bilpleie', kind: 'ut', detail: '37 s', when: '25 min siden' },
  { name: 'Gruppesamtale', kind: 'inn', detail: '12 min · 4 personer', when: '1 t siden', group: 4 },
  { name: 'Skjult nummer', kind: 'tapt', detail: '', when: '3 t siden' },
  { name: 'Emma V.', kind: 'ut', detail: '2 min', when: 'I går' },
];

export type Voicemail = { initials: string; name: string; when: string; length: string; isNew: boolean; levels: number[] };
const lv = (seed: number) => Array.from({ length: 28 }, (_, i) => 6 + Math.round(Math.abs(Math.sin(i * 1.7 + seed)) * 16));
export const voicemails: Voicemail[] = [
  { initials: 'MB', name: 'Mia Berg', when: 'I dag 18:40', length: '0:24', isNew: true, levels: lv(1) },
  { initials: 'JH', name: 'Jonas H.', when: 'I dag 17:02', length: '0:11', isNew: true, levels: lv(2) },
  { initials: 'OB', name: 'Oslo Bilpleie', when: 'I går', length: '0:31', isNew: false, levels: lv(3) },
];

// Nødnumre (samme som Config.EmergencyNumbers på serveren). Virker fra låseskjermen uten kode.
export const EMERGENCY: Record<string, { label: string; who: string }> = {
  '112': { label: 'Nødsamtale 112', who: 'Politi' },
  '113': { label: 'Nødsamtale 113', who: 'Ambulanse' },
};

export type Msg = { id?: number; from: 'me' | string; loc?: { x: number; y: number }; text?: string; image?: boolean; photo?: string; location?: string; time?: string; ad?: { title: string; price: string; place: string }; contact?: { name: string; number: string } };
export type Thread = { id: number; title: string; initials: string; group?: boolean; members?: number; unread: number; time: string; messages: Msg[]; memberList?: { number: string; name: string }[]; draftTo?: string[]; readUpTo?: number };
export const threads: Thread[] = [
  { id: 1, title: 'Gjengen', initials: 'G', group: true, members: 5, unread: 3, time: '19:31', messages: [
    { from: 'Amir K.', text: 'Hvem kjører i kveld?' },
    { from: 'Jonas H.', text: 'Jeg kan ta Sultan-en' },
    { from: 'me', text: 'Jeg er med! Møtes 21:00?' },
    { from: 'Mia Berg', text: 'Perfekt, jeg tar med Emma og Julie også. Vi møtes ved Karl Johan.' },
    { from: 'me', text: 'Høres bra ut' },
  ] },
  { id: 2, title: 'Mia Berg', initials: 'MB', unread: 2, time: '19:28', messages: [
    { from: 'Mia Berg', text: 'Hei! Kommer du til Karl Johan i kveld?' },
    { from: 'me', text: 'Ja, er der om 10' },
    { from: 'Mia Berg', image: true },
    { from: 'Mia Berg', location: 'Karl Johan' },
    { from: 'Mia Berg', text: 'Er du på vei? Vi venter ved Karl Johan, ta med deg Jonas.' },
    { from: 'me', text: 'Svinger inn nå!' },
  ] },
  { id: 3, title: 'Jonas H.', initials: 'JH', unread: 0, time: '18:40', messages: [{ from: 'Jonas H.', location: 'Aker Brygge' }] },
  { id: 4, title: 'Oslo Bilpleie', initials: 'OB', unread: 0, time: '17:02', messages: [{ from: 'Oslo Bilpleie', text: 'Bilen din er klar for henting.' }] },
  { id: 5, title: 'Emma V.', initials: 'EV', unread: 0, time: 'I går', messages: [{ from: 'me', text: 'Takk for i går!' }] },
];

export const notes = [
  { id: 1, title: 'Pin til garasjen', body: 'Kode 4417. Ikke del med Jonas.', when: 'I dag', pinned: true, folder: 'Privat' },
  { id: 2, title: 'Handleliste', body: '', when: 'I dag', folder: 'Handleliste', checklist: [['Reparasjonssett', true], ['Kaffe', true], ['Bensinkanne', false], ['Blomster', false]] as [string, boolean][] },
  { id: 3, title: 'Møte på Ullevål', body: 'Ta med papirene til bilen og spør om forsikring.', when: 'I går', folder: 'Jobb' },
  { id: 4, title: 'Ideer', body: 'Kafé ved Aker Brygge? Sjekk Torget for lokaler.', when: 'Man.', folder: 'Privat' },
];

export const events = [
  { time: '10:00 – 11:30', title: 'Møte med politiet', place: 'Grønland', color: 'var(--acc)' },
  { time: '17:00', title: 'Hent bilen', place: 'Oslo Bilpleie', color: 'var(--warning)' },
  { time: '20:00', title: 'Middag med Mia', place: 'Aker Brygge', color: 'var(--success)' },
];

export type Tx = { name: string; desc: string; amount: number; time: string; day: string; month: string; icon: 'in' | 'out' | 'card' | 'invoice' };
export const transactions: Tx[] = [
  { name: 'Mia Berg', desc: 'Overføring inn', amount: 500, time: '14:02', day: 'I dag', month: 'Oktober', icon: 'in' },
  { name: 'Rema 1000 Grünerløkka', desc: 'Kortkjøp', amount: -86, time: '11:40', day: 'I dag', month: 'Oktober', icon: 'card' },
  { name: 'Oslo Bilpleie', desc: 'Faktura #1042', amount: -1250, time: '19:15', day: 'I går', month: 'Oktober', icon: 'invoice' },
  { name: 'Oslo kommune', desc: 'Lønn', amount: 12400, time: '08:00', day: 'I går', month: 'Oktober', icon: 'in' },
  { name: 'Jonas H.', desc: 'Overføring ut', amount: -2000, time: '21:30', day: '13. oktober', month: 'Oktober', icon: 'out' },
  { name: 'Circle K Storo', desc: 'Kortkjøp', amount: -640, time: '16:12', day: '28. september', month: 'September', icon: 'card' },
  { name: 'Oslo kommune', desc: 'Lønn', amount: 12400, time: '08:00', day: '20. september', month: 'September', icon: 'in' },
];

export const invoices = [
  { from: 'Oslo Bilpleie', nr: 'Faktura #1042', note: 'Polering og reparasjon', amount: 1250, due: 'Forfaller i morgen', urgent: true },
  { from: 'Ullevål sykehus', nr: 'Faktura #3318', note: 'Behandling på legevakt', amount: 5200, due: 'Forfaller om 6 dager', urgent: false },
];

export const employees = [
  { initials: 'AN', name: 'Alex Nordby', role: 'Sjef', onDuty: true, hours: 38, pay: 12400 },
  { initials: 'JH', name: 'Jonas H.', role: 'Mekaniker', onDuty: true, hours: 32, pay: 9600 },
  { initials: 'EV', name: 'Emma V.', role: 'Mekaniker', onDuty: true, hours: 30, pay: 9000 },
  { initials: 'JL', name: 'Julie L.', role: 'Lærling', onDuty: false, hours: 22, pay: 4400 },
  { initials: 'MB', name: 'Mia Berg', role: 'Resepsjon', onDuty: false, hours: 31, pay: 6200 },
];

export const vehicles = [
  { name: 'Karin Sultan RS', plate: '48 SHF 213', state: 'I garasjen', loc: 'Tøyen, plass 12', fuel: 72, engine: 94, body: 81 },
  { name: 'Pegassi Faggio', plate: '12 OSL 904', state: 'Ute', loc: 'Aker Brygge', fuel: 40, engine: 88, body: 92 },
  { name: 'Vapid Sandking', plate: '07 BRT 551', state: 'Beslaglagt', loc: 'Grønland', fuel: 15, engine: 60, body: 35 },
  { name: 'Bravado Buffalo', plate: '33 PDX 118', state: 'I garasjen', loc: 'Karl Johan, plass 3', fuel: 100, engine: 100, body: 98 },
];

export const properties = [
  { name: 'Villa i Holmenkollen', addr: 'Holmenkollveien 82', type: 'Eier', state: 'Betalt' },
  { name: 'Leilighet, Frogner', addr: 'Bygdøy allé 7', type: 'Leier', state: 'Husleie 20.10' },
];

export const listings = [
  { title: 'Karin Sultan RS', price: '185 000 kr', place: 'Grünerløkka', icon: 'car', cat: 'Kjøretøy' },
  { title: 'Villa, Holmenkollen', price: '4,2 mill kr', place: 'Holmenkollen', icon: 'house', cat: 'Eiendom' },
  { title: 'Verktøysett', price: '2 400 kr', place: 'Lillestrøm', icon: 'wrench', cat: 'Ting' },
  { title: 'Pegassi Faggio', price: '9 500 kr', place: 'Aker Brygge', icon: 'car', cat: 'Kjøretøy' },
];

export const posts = [
  { initials: 'AK', name: 'Amir K.', handle: '@amirk', time: '2m', text: 'Noen som vet hvem som åpner ny kafé ved Aker Brygge? Ser bra ut.', rts: 3, favs: 12 },
  { initials: 'EV', name: 'Emma V.', handle: '@emmav', time: '1t', text: 'Solnedgang over Bygdøy i kveld.', image: true, repost: 'Mia Berg', rts: 6, favs: 124, faved: true },
  { initials: 'OB', name: 'Oslo Bilpleie', handle: '@oslobilpleie', time: '3t', text: 'Åpent til 22 i kveld. Kom innom for polering.', rts: 1, favs: 8 },
];

export const leaderboard = [
  ['Emma V.', 88], ['Jonas H.', 76], ['Mia Berg', 63], ['Amir K.', 55], ['Julie L.', 47],
] as [string, number][];

export const formatKr = (n: number) => `${n < 0 ? '− ' : n > 0 ? '+ ' : ''}${Math.abs(n).toLocaleString('nb-NO').replace(/,/g, ' ')} kr`;
export const kr = (n: number) => `${n.toLocaleString('nb-NO').replace(/,/g, ' ')} kr`;
