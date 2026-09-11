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
// Hair-only cleanup: retain scalp-connected strands, including long hair below
// the face. A small connectivity radius bridges antialiasing gaps, not facial features.
function cleanHairMask(buffer) {
    const png = PNG.sync.read(buffer);
    const {width, height, data} = png;
    const labels = new Int32Array(width * height);
    const queue = new Int32Array(labels.length);
    const groups = [];
    const radius = Math.max(1, Math.round(Math.min(width, height) / 256));
    for (let pixel = 0; pixel < labels.length; pixel++) {
        if (labels[pixel] || data[pixel * 4 + 3] < 20) continue;
        const id = groups.length + 1;
        let head = 0, tail = 1, top = height;
        queue[0] = pixel; labels[pixel] = id;
        while (head < tail) {
            const current = queue[head++];
            const x = current % width, y = Math.floor(current / width);
            top = Math.min(top, y);
            for (let dy = -radius; dy <= radius; dy++) for (let dx = -radius; dx <= radius; dx++) {
                const nx = x + dx, ny = y + dy;
                if (nx < 0 || nx >= width || ny < 0 || ny >= height) continue;
                const next = ny * width + nx;
                if (!labels[next] && data[next * 4 + 3] >= 20) {
                    labels[next] = id; queue[tail++] = next;
                }
            }
        }
        groups.push({id, size: tail, top});
    }
    const significant = groups.filter(g => g.size >= Math.max(8, width * height * 0.0005));
    const anchor = significant.sort((a,b) => a.top - b.top || b.size - a.size)[0];
    const keep = new Set(anchor ? groups.filter(g => g.top <= anchor.top + Math.max(2, height * 0.025)).map(g => g.id) : []);
    for (let pixel = 0; pixel < labels.length; pixel++) {
        if (keep.has(labels[pixel])) continue;
        // Preserve soft edge pixels only alongside retained hair.
        let edge = false;
        if (!labels[pixel] && data[pixel * 4 + 3] > 0) {
            const x = pixel % width, y = Math.floor(pixel / width);
            for (let dy = -1; dy <= 1 && !edge; dy++) for (let dx = -1; dx <= 1; dx++) {
                const nx = x + dx, ny = y + dy;
                if (nx >= 0 && nx < width && ny >= 0 && ny < height && keep.has(labels[ny * width + nx])) { edge = true; break; }
            }
        }
        if (!edge) data[pixel * 4 + 3] = 0;
    }
    return PNG.sync.write(png);
}
// Transparent pixels must contain no hidden face RGB, including in image viewers
// that ignore alpha. Drawable zero is the freemode bald reference, not a hairstyle.
function finalizeImage(buffer, emptyHair = false, cleanBorder = false) {
    const png = PNG.sync.read(buffer);
    // Disconnected studio fragments at the bottom edge are not part of the item.
    // Never trim the main silhouette or interior details.
    if (cleanBorder) {
        const {width:w,height:h,data}=png, seen=new Uint8Array(w*h);
        for(let x=0;x<w;x++) {
            const start=(h-1)*w+x;
            if(seen[start] || data[start*4+3]===0) continue;
            const group=[start]; seen[start]=1;
            let minY=h;
            for(let k=0;k<group.length;k++) {
                const p=group[k],px=p%w,py=Math.floor(p/w); minY=Math.min(minY,py);
                for(let dy=-1;dy<=1;dy++) for(let dx=-1;dx<=1;dx++) {
                    const nx=px+dx,ny=py+dy,n=ny*w+nx;
                    if(nx<0||nx>=w||ny<0||ny>=h||seen[n]||data[n*4+3]===0) continue;
                    seen[n]=1;group.push(n);
                }
            }
            if(group.length<w*h*.003 && minY>h*.9) for(const p of group) data.fill(0,p*4,p*4+4);
        }
    }
    for (let i = 0; i < png.data.length; i += 4) {
        if (emptyHair || png.data[i + 3] === 0) png.data.fill(0, i, i + 4);
    }
    return PNG.sync.write(png);
}
// A neutral supporting head, with the accessory/overlay kept in its own colors.
// The reference must use exactly the same model, pose, framing and lighting.
function mannequin(primaryBuffer, referenceBuffer, threshold = 24) {
    const p = PNG.sync.read(primaryBuffer), ref = PNG.sync.read(referenceBuffer);
    if (p.width !== ref.width || p.height !== ref.height) throw new Error('Mannequin reference resolution mismatch');
    for (let i = 0; i < p.data.length; i += 4) {
        const delta = Math.max(...[0,1,2].map(c => Math.abs(p.data[i+c]-ref.data[i+c])));
        if (delta >= threshold) continue;
        // Keep magenta untouched for the following chroma pass.
        if ((p.data[i] > 150 && p.data[i+2] > 150 && p.data[i+1] < 110) ||
            (p.data[i+1] > 120 && p.data[i] < 70 && p.data[i+2] < 100)) continue;
        const gray = Math.min(235, Math.round(35 + .92*(.2126*p.data[i]+.7152*p.data[i+1]+.0722*p.data[i+2])));
        p.data[i] = p.data[i+1] = p.data[i+2] = gray;
    }
    return PNG.sync.write(p);
}
function graySkin(primaryBuffer, alternateBuffer, threshold = 30) {
    const p = PNG.sync.read(primaryBuffer), alternate = PNG.sync.read(alternateBuffer);
    if(p.width!==alternate.width||p.height!==alternate.height) throw new Error('Skin matte resolution mismatch');
    for (let i = 0; i < p.data.length; i += 4) {
        // No dilation: expanding this mask would recolor adjacent mask/glove pixels.
        const delta=Math.max(...[0,1,2].map(c=>Math.abs(p.data[i+c]-alternate.data[i+c])));
        if (delta<threshold || p.data[i+3] === 0) continue;
        const gray = Math.min(235, Math.round(35 + .92*(.2126*p.data[i]+.7152*p.data[i+1]+.0722*p.data[i+2])));
        p.data[i] = p.data[i+1] = p.data[i+2] = gray;
    }
    return PNG.sync.write(p);
}
// Two renders of the original sprite recover alpha without deleting white/black ink.
function recoverSprite(blackBuffer, whiteBuffer) {
    const p=PNG.sync.read(blackBuffer), white=PNG.sync.read(whiteBuffer);
    if(p.width!==white.width||p.height!==white.height) throw Error('Sprite reference resolution mismatch');
    let visible=0;
    for(let i=0;i<p.data.length;i+=4) {
        const alpha=Math.max(0,Math.min(1,1-((white.data[i]-p.data[i])+(white.data[i+1]-p.data[i+1])+(white.data[i+2]-p.data[i+2]))/765));
        if(alpha<.02) {p.data.fill(0,i,i+4);continue;}
        for(let c=0;c<3;c++) p.data[i+c]=Math.min(255,Math.round(p.data[i+c]/alpha));
        p.data[i+3]=Math.round(alpha*255);visible++;
    }
    if(visible<16) throw Error('Original tattoo texture rendered empty; existing artwork was not replaced');
    return PNG.sync.write(p);
}
module.exports = { removeSkin, isolateOverlay, cleanHairMask, finalizeImage, mannequin, graySkin, recoverSprite };
