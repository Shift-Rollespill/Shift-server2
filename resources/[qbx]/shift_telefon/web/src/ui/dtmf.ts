// Tastetoner på tastaturet i Telefon: ekte DTMF (to toner per tast), laget med WebAudio, så det trengs
// ingen lydfiler. Følger volumet for media og er av i Lydløs.
const TONES: Record<string, [number, number]> = {
  '1': [697, 1209], '2': [697, 1336], '3': [697, 1477],
  '4': [770, 1209], '5': [770, 1336], '6': [770, 1477],
  '7': [852, 1209], '8': [852, 1336], '9': [852, 1477],
  '*': [941, 1209], '0': [941, 1336], '#': [941, 1477],
};
let ctx: AudioContext | undefined;

export function dtmf(key: string, volume: number) {
  const f = TONES[key];
  if (!f || volume <= 0) return;
  try {
    ctx ??= new AudioContext();
    if (ctx.state === 'suspended') ctx.resume();
    const t = ctx.currentTime;
    const g = ctx.createGain();
    const peak = 0.16 * volume;
    g.gain.setValueAtTime(0, t);
    g.gain.linearRampToValueAtTime(peak, t + 0.005);
    g.gain.setValueAtTime(peak, t + 0.11);
    g.gain.linearRampToValueAtTime(0, t + 0.14);
    g.connect(ctx.destination);
    for (const hz of f) {
      const o = ctx.createOscillator();
      o.frequency.value = hz;
      o.connect(g);
      o.start(t);
      o.stop(t + 0.15);
    }
  } catch {
    /* ingen lyd tilgjengelig */
  }
}
