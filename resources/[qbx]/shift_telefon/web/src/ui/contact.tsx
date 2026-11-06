// Lagre et nummer som kontakt fra der du ser det (anropslisten, en meldingstråd). Samme lagring som
// «Ny kontakt» i Telefon: serveren får navn og nummer, og kontaktlisten i telefonen oppdateres med en gang.
import { useEffect, useState } from 'react';
import { formatNumber } from '../bridge';
import { fetchNui } from '../nui';
import { useStore } from '../store';
import { Sheet, Spacer } from './index';

const digits = (n: string) => n.replace(/\D/g, '');
const initialsOf = (n: string) => n.split(' ').map((w) => w[0] ?? '').join('').slice(0, 2).toUpperCase();

/** Nummer som kan lagres: vanlige telefonnummer, ikke bedrifter (job:...) eller nødnumre. */
export const canSave = (n?: string) => !!n && /^\d{8,12}$/.test(n);

/** Om nummeret allerede er lagret. */
export const isSaved = (n: string) => useStore.getState().contacts.some((c) => digits(c.number) === digits(n));

export async function saveContact(name: string, number: string): Promise<boolean> {
  const st = useStore.getState();
  let id = Date.now();
  if (st.live) {
    const res = await fetchNui<number | false>('saveContact', { name, number: digits(number) });
    if (!res) return false;
    id = res;
  }
  useStore.setState({ contacts: [...useStore.getState().contacts, { id, name, number: digits(number), initials: initialsOf(name) }] });
  return true;
}

export const SaveContactSheet = ({ open, number, suggestion = '', onClose, onSaved }: { open: boolean; number: string; suggestion?: string; onClose: () => void; onSaved?: (name: string) => void }) => {
  const showToast = useStore((s) => s.showToast);
  const [name, setName] = useState('');
  const [busy, setBusy] = useState(false);
  useEffect(() => { if (open) { setName(suggestion); setBusy(false); } }, [open, suggestion]);
  const ok = name.trim().length > 0 && !busy;
  const save = async () => {
    if (!ok) return;
    setBusy(true);
    const done = await saveContact(name.trim(), number);
    setBusy(false);
    if (!done) return showToast('Kunne ikke lagre kontakten');
    showToast(`${name.trim()} er lagret`);
    onSaved?.(name.trim());
    onClose();
  };
  return (
    <Sheet open={open} title="Lagre kontakt" onClose={onClose}>
      <div style={{ width: '100%' }}><div className="field-label">Navn</div>
        <input className="field" placeholder="Skriv navn" value={name} maxLength={40} autoFocus onChange={(e) => setName(e.target.value)} onKeyDown={(e) => e.key === 'Enter' && save()} />
      </div>
      <div style={{ width: '100%' }}><div className="field-label">Telefonnummer</div><div className="field">{formatNumber(digits(number))}</div></div>
      <Spacer h={4} />
      <button className="btn primary" style={{ opacity: ok ? 1 : 0.4 }} onClick={save}>{busy ? 'Lagrer …' : 'Lagre kontakt'}</button>
      <button className="btn secondary" onClick={onClose}>Avbryt</button>
    </Sheet>
  );
};
