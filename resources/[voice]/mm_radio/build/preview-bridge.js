// Runs only in the local review page; game messages and callbacks stay unchanged.
if (!window.invokeNative && new URLSearchParams(location.search).has('preview')) {
  document.body.classList.add('radio-preview');
  let radioSize = 50;
  const fit = () => document.body.style.setProperty('--preview-scale', Math.min(1.15 * radioSize / 50, (innerHeight - 36) / 660, (innerWidth - 24) / 326));
  window.addEventListener('preview-radio-size', event => {radioSize = event.detail; fit();});
  fit(); window.addEventListener('resize', fit);
  const state = { radioId: 1, onRadio: false, channel: 0, volume: 50, maxChannel: 1000, time: '14:32', battery: 85, insideJammerZone: false, userData: { radioSizeMultiplier: 50, overlaySizeMultiplier: 50, radio: {coords:{x:0,y:0}}, enableClicks:true } };
  window.postMessage({action:'setRadioVisible',data:state}, location.origin);
  window.addEventListener('message', e => {
    if (e.origin !== location.origin || e.source !== parent) return;
    if (e.data.type === 'blank-screen') document.querySelector('.radio-screen')?.style && (document.querySelector('.radio-screen').style.visibility = e.data.blank ? 'hidden' : 'visible');
    if (e.data.type === 'preview-battery') window.postMessage({action:'updateRadio',data:{battery:e.data.empty ? 0 : 85}}, location.origin);
  });
}
