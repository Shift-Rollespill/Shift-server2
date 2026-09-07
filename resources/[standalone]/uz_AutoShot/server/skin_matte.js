const { PNG } = require('pngjs');

// Only compare captures made at the same pose, resolution and camera position.
// Skin responds to the changed head-blend tone; fabric must remain unchanged.
function removeSkin(primaryBuffer, alternateBuffer, threshold = 30) {
    const original = PNG.sync.read(primaryBuffer);
    const alternate = PNG.sync.read(alternateBuffer);
    if (original.width !== alternate.width || original.height !== alternate.height) throw new Error('Skin matte resolution mismatch');
    const { width, height, data } = original;
    const mask = new Uint8Array(width * height);
    for (let pixel = 0; pixel < mask.length; pixel++) {
        const i = pixel * 4;
        const delta = Math.max(...[0, 1, 2].map(c => Math.abs(data[i+c] - alternate.data[i+c])));
        if (delta >= threshold) mask[pixel] = 1;
    }
    // One-pixel expansion removes antialiased skin edges without large cutouts.
    for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
        let skin = false;
        for (let dy = -1; dy <= 1 && !skin; dy++) for (let dx = -1; dx <= 1; dx++) {
            const nx = x+dx, ny = y+dy;
            if (nx>=0 && nx<width && ny>=0 && ny<height && mask[ny*width+nx]) { skin = true; break; }
        }
        if (skin) data[(y*width+x)*4+3] = 0;
    }
    return PNG.sync.write(original);
}
function isolateOverlay(primaryBuffer, baselineBuffer, threshold = 12) {
    const a = PNG.sync.read(primaryBuffer), b = PNG.sync.read(baselineBuffer);
    if (a.width !== b.width || a.height !== b.height) throw new Error('Overlay baseline resolution mismatch');
    for (let i = 0; i < a.data.length; i += 4) {
        const delta = Math.max(Math.abs(a.data[i]-b.data[i]),Math.abs(a.data[i+1]-b.data[i+1]),Math.abs(a.data[i+2]-b.data[i+2]));
        if (delta < threshold) a.data[i+3] = 0;
    }
    return PNG.sync.write(a);
}
module.exports = { removeSkin, isolateOverlay };
