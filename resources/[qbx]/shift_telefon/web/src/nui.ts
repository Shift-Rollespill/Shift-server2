// Bro mellom NUI og Lua-klienten. I nettleseren svarer vi med testdata.
export const isBrowser = !(window as unknown as { invokeNative?: unknown }).invokeNative;

const resource = (window as unknown as { GetParentResourceName?: () => string }).GetParentResourceName?.() ?? 'shift_telefon';

export async function fetchNui<T = unknown>(event: string, data: unknown = {}, mock?: T): Promise<T> {
  if (isBrowser) return mock as T;
  const res = await fetch(`https://${resource}/${event}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data),
  });
  return res.json();
}

type Handler = (data: any) => void;
const handlers = new Map<string, Set<Handler>>();

// Flere kan lytte på samme melding (f.eks. «message» i både Meldinger og varsler). Returnerer avmelding.
export function onNui(action: string, handler: Handler) {
  if (!handlers.has(action)) handlers.set(action, new Set());
  handlers.get(action)!.add(handler);
  return () => { handlers.get(action)?.delete(handler); };
}

window.addEventListener('message', (e: MessageEvent) => {
  const { action, data } = e.data ?? {};
  if (action) handlers.get(action)?.forEach((h) => h(data));
});

// lar dev-panelet sende samme meldinger som Lua gjør
export function emitDev(action: string, data?: unknown) {
  window.postMessage({ action, data }, '*');
}
