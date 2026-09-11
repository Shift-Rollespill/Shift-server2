// Preserve the native texture's alpha and resolution. Never substitute an opaque fallback.
async function convert(message) {
  let answer = null;
  try {
    if (!/^[\w-]+$/.test(message.pMugShotTxd) || message.pMugShotTxd === 'none') throw new Error('Invalid texture');
    const img = new Image();
    img.crossOrigin = 'anonymous';
    await new Promise((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error('Portrait timeout')), 7000);
      img.onload = () => { clearTimeout(timer); resolve(); };
      img.onerror = () => { clearTimeout(timer); reject(new Error('Portrait unavailable')); };
      img.src = `https://nui-img/${message.pMugShotTxd}/${message.pMugShotTxd}?t=${message.id}`;
    });
    if (!img.naturalWidth || !img.naturalHeight) throw new Error('Empty portrait');
    const canvas = document.createElement('canvas');
    canvas.width = img.naturalWidth;
    canvas.height = img.naturalHeight;
    const ctx = canvas.getContext('2d');
    ctx.drawImage(img, 0, 0);
    if (message.transparent) {
      const pixels = ctx.getImageData(0, 0, canvas.width, canvas.height).data;
      let clear = 0, visible = 0;
      for (let i = 3; i < pixels.length; i += 4) {
        if (pixels[i] < 10) clear++;
        if (pixels[i] > 200) visible++;
      }
      if (!clear || !visible) throw new Error('Missing transparent portrait');
    }
    answer = (message.transparent ? ShiftPortrait.clean(canvas) : canvas).toDataURL('image/png');
  } catch (error) {
    console.warn('Kunne ikke ta portrett:', error.message);
  }
  await fetch(`https://${GetParentResourceName()}/Answer`, {
    method: 'POST', headers: {'Content-Type': 'application/json'},
    body: JSON.stringify({Id: message.id, Answer: answer})
  }).catch(() => {});
}
window.addEventListener('message', ({data}) => {
  if (data && data.type === 'convert') convert(data);
});
