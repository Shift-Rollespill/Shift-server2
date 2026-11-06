// Talepost: hilsenen spilles (lb-phone sine lydklipp: «part-1», nummeret siffer for siffer, «part-2», pip),
// så tas beskjeden opp fra mikrofonen i høyst 60 sekunder og lastes opp til Fivemanage som et bilde.
import { fetchNui } from '../nui';

const MAX_SECONDS = 60;
const BARS = 34;

const play = (src: string, volume = 0.8) => new Promise<void>((done) => {
  const a = new Audio(src);
  a.volume = volume;
  const finish = () => done();
  a.onended = finish;
  a.onerror = finish;
  a.play().catch(finish);
  window.setTimeout(finish, 15000);   // «part-2» er drøyt 8 sekunder
});

let cancelled = false;

/** Spiller hilsenen for nummeret. Avbrytes den (legg på), svarer den false. */
export async function playGreeting(number: string): Promise<boolean> {
  cancelled = false;
  const clips = ['lyd/talepost/part-1.mp3', ...number.replace(/\D/g, '').split('').map((d) => `lyd/talepost/tall/${d}.mp3`), 'lyd/talepost/part-2.mp3', 'lyd/pip.wav'];
  for (const c of clips) {
    if (cancelled) return false;
    await play(c);
  }
  return !cancelled;
}

export type Recording = { stop: () => void; cancel: () => void; done: Promise<{ blob: Blob; seconds: number; levels: number[] } | null> };

/** Tar opp fra mikrofonen. stop() sender, cancel() kaster opptaket. Lydnivåene blir kurven i Talepost. */
export async function record(onTick: (seconds: number, level: number) => void): Promise<Recording | null> {
  let stream: MediaStream;
  try {
    stream = await navigator.mediaDevices.getUserMedia({ audio: true });
  } catch {
    return null;
  }
  const type = ['audio/webm;codecs=opus', 'audio/webm', 'audio/ogg'].find((t) => MediaRecorder.isTypeSupported(t)) ?? '';
  const rec = new MediaRecorder(stream, type ? { mimeType: type } : undefined);
  const chunks: Blob[] = [];
  rec.ondataavailable = (e) => { if (e.data.size) chunks.push(e.data); };

  const ctx = new AudioContext();
  const analyser = ctx.createAnalyser();
  analyser.fftSize = 256;
  ctx.createMediaStreamSource(stream).connect(analyser);
  const buf = new Uint8Array(analyser.frequencyBinCount);
  const samples: number[] = [];
  const started = performance.now();
  let throwAway = false;

  const timer = window.setInterval(() => {
    analyser.getByteTimeDomainData(buf);
    let peak = 0;
    for (const v of buf) peak = Math.max(peak, Math.abs(v - 128) / 128);
    samples.push(peak);
    const secs = (performance.now() - started) / 1000;
    onTick(secs, peak);
    if (secs >= MAX_SECONDS) rec.stop();
  }, 100);

  const done = new Promise<{ blob: Blob; seconds: number; levels: number[] } | null>((resolve) => {
    rec.onstop = () => {
      window.clearInterval(timer);
      stream.getTracks().forEach((t) => t.stop());
      ctx.close().catch(() => {});
      if (throwAway || !chunks.length) return resolve(null);
      const seconds = Math.min(MAX_SECONDS, Math.max(1, Math.round((performance.now() - started) / 1000)));
      // Kurven: like mange streker som i lista, hver er høyeste nivå i sin del av opptaket.
      const per = Math.max(1, Math.floor(samples.length / BARS));
      const levels = Array.from({ length: BARS }, (_, i) => Math.min(1, Math.max(...samples.slice(i * per, (i + 1) * per), 0) * 1.6));
      resolve({ blob: new Blob(chunks, { type: type || 'audio/webm' }), seconds, levels });
    };
  });
  rec.start(250);
  return {
    stop: () => { if (rec.state !== 'inactive') rec.stop(); },
    cancel: () => { throwAway = true; cancelled = true; if (rec.state !== 'inactive') rec.stop(); },
    done,
  };
}

export const cancelGreeting = () => { cancelled = true; };

/** Laster opp beskjeden og lagrer den hos mottakeren. */
export async function sendVoicemail(blob: Blob, seconds: number, levels: number[]): Promise<boolean> {
  try {
    const url = await fetchNui<string | false>('photoUploadUrl');
    if (!url) return false;
    const form = new FormData();
    form.append('file', blob, `talepost-${Date.now()}.webm`);
    const res = await fetch(url, { method: 'POST', body: form });
    const link = (await res.json())?.data?.url;
    if (typeof link !== 'string') return false;
    return (await fetchNui<boolean>('saveVoicemail', { url: link, duration: seconds, levels })) === true;
  } catch {
    return false;
  }
}
