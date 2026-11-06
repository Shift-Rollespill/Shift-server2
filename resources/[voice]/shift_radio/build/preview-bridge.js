// Runs only in the local review page: fits the radio to the window. Demo data and the
// simulated game live in radio.js (Preview); game messages and callbacks are unchanged.
if (!window.invokeNative && new URLSearchParams(location.search).has('preview')) {
  let radioSize = 50;
  const fit = () => document.body.style.setProperty('--preview-scale', Math.min(1.15 * radioSize / 50, (innerHeight - 36) / 660, (innerWidth - 24) / 326));
  window.addEventListener('preview-radio-size', event => { radioSize = event.detail; fit(); });
  fit(); window.addEventListener('resize', fit);
}
