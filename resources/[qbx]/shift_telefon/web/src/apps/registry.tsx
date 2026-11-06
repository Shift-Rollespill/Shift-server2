import { lazy, type ComponentType } from 'react';

// Hver app lastes først når den åpnes, så selve telefonen (lås, hjem, varsler) holder seg liten.
const pick = <K extends string>(load: () => Promise<Record<K, ComponentType>>, key: K) =>
  lazy(() => load().then((m) => ({ default: m[key] })));

export const APP_COMPONENTS: Record<string, ComponentType> = {
  telefon: lazy(() => import('./telefon')),
  meldinger: lazy(() => import('./meldinger')),
  kamera: pick(() => import('./verktoy'), 'Kamera'),
  bilder: pick(() => import('./verktoy'), 'Bilder'),
  notater: pick(() => import('./verktoy'), 'Notater'),
  kalender: pick(() => import('./verktoy'), 'Kalender'),
  innstillinger: lazy(() => import('./innstillinger')),
  appstore: lazy(() => import('./appstore')),
  mobilbank: lazy(() => import('./mobilbank')),
  lifeinvader: lazy(() => import('./lifeinvader')),
  torget: pick(() => import('./eiendeler'), 'Torget'),
  garasje: pick(() => import('./eiendeler'), 'Garasje'),
  eiendom: pick(() => import('./eiendeler'), 'Eiendom'),
  firma: lazy(() => import('./firma')),
  stack: lazy(() => import('./stack')),
  vaer: lazy(() => import('./vaer')),
  crypto: lazy(() => import('./crypto')),
  berging: lazy(() => import('./berging')),
};
