import type { IconDefinition } from '@fortawesome/fontawesome-svg-core';
import * as I from '../icons';

export type AppMeta = {
  id: string;
  name: string;
  icon: IconDefinition;
  colors?: [string, string];
  accent: string; // css-klasse for aksent inni appen
  system: boolean;
  desc: string;
};

export const APPS: Record<string, AppMeta> = {
  telefon: { id: 'telefon', name: 'Telefon', icon: I.faPhone, colors: ['#34C463', '#11712F'], accent: 'app-telefon', system: true, desc: 'Kontakter, anrop, tastatur og talepost i én app.' },
  meldinger: { id: 'meldinger', name: 'Meldinger', icon: I.faComment, accent: 'app-default', system: true, desc: 'Samtaler og grupper. Bilder og posisjon.' },
  kamera: { id: 'kamera', name: 'Kamera', icon: I.faCamera, accent: 'app-default', system: true, desc: 'Bilder og video, også i fullskjerm.' },
  bilder: { id: 'bilder', name: 'Bilder', icon: I.faImages, accent: 'app-default', system: true, desc: 'Alle bilder og album.' },
  notater: { id: 'notater', name: 'Notater', icon: I.faNoteSticky, accent: 'app-default', system: true, desc: 'Notater og sjekklister.' },
  kalender: { id: 'kalender', name: 'Kalender', icon: I.faCalendarDays, accent: 'app-default', system: true, desc: 'Avtaler med påminnelse.' },
  innstillinger: { id: 'innstillinger', name: 'Innstillinger', icon: I.faGear, accent: 'app-default', system: true, desc: 'Bakgrunn, lyd, PIN, skjult nummer og del kontakt.' },
  appstore: { id: 'appstore', name: 'App Store', icon: I.faBagShopping, accent: 'app-default', system: true, desc: 'Last ned flere apper.' },
  mobilbank: { id: 'mobilbank', name: 'Mobilbank', icon: I.faBuildingColumns, colors: ['#2F6FE4', '#173B8F'], accent: 'app-fleeca', system: false, desc: 'Saldo, betalinger og fakturaer i banken din.' },
  lifeinvader: { id: 'lifeinvader', name: 'Lifeinvader', icon: I.faUserGroup, colors: ['#E2384F', '#8C1227'], accent: 'app-lifeinvader', system: false, desc: 'Del innlegg og chat med venner og grupper.' },
  torget: { id: 'torget', name: 'Torget', icon: I.faTag, colors: ['#F07A2E', '#A3410E'], accent: 'app-torget', system: false, desc: 'Kjøp og selg biler, boliger og ting trygt.' },
  garasje: { id: 'garasje', name: 'Garasje', icon: I.faCarSide, accent: 'app-default', system: false, desc: 'Se kjøretøyene dine og hvor de står.' },
  eiendom: { id: 'eiendom', name: 'Eiendom', icon: I.faHouse, accent: 'app-default', system: false, desc: 'Oversikt over boligene dine.' },
  firma: { id: 'firma', name: 'Firma', icon: I.faBriefcase, colors: ['#7357E6', '#35228F'], accent: 'app-firma', system: false, desc: 'Ansatte, lønn og regnskap for bedriften din.' },
  vaer: { id: 'vaer', name: 'Vær', icon: I.faCloudSun, colors: ['#4D9CF2', '#1A4A9C'], accent: 'app-vaer', system: true, desc: 'Været i Oslo nå og de neste dagene.' },
  crypto: { id: 'crypto', name: 'Crypto', icon: I.faCoins, colors: ['#8BC53F', '#3B6A10'], accent: 'app-crypto', system: false, desc: 'Kjøp og selg aksjer og Fruitcoin med pengene i Mobilbank.' },
  berging: { id: 'berging', name: 'Berging', icon: I.faTruckPickup, colors: ['#E2B91F', '#7A5C05'], accent: 'app-berging', system: true, desc: 'Bestill tauing, eller ta oppdrag hvis du jobber i Trygg Berging.' },
  stack: { id: 'stack', name: 'Stack', icon: I.faLayerGroup, colors: ['#E7A92C', '#8A5806'], accent: 'app-stack', system: false, desc: 'Stable blokker. Rekorden deles med PC-ene.' },
};

export const HOME_GRID = ['innstillinger', 'mobilbank', 'lifeinvader', 'torget', 'garasje', 'eiendom', 'notater', 'kalender', 'bilder', 'vaer', 'firma', 'berging', 'stack', 'crypto'];
export const DOCK = ['telefon', 'meldinger', 'appstore', 'kamera'];

// Apper som ikke er koblet til serveren ennå. I spillet skjules de, så ingen ser testdata. Alle er ferdige nå.
export const UNFINISHED: string[] = [];
export const usable = (id: string, live: boolean) => !(live && UNFINISHED.includes(id));
