const path = require('path');
const fs   = require('fs');
const { PNG } = require('pngjs');
const tattooScores = new Map();

const RESOURCE   = GetCurrentResourceName();
const RES_PATH   = GetResourcePath(RESOURCE);
const { removeSkin, isolateOverlay, cleanHairMask, finalizeImage, mannequin, graySkin, recoverSprite } = require(path.join(RES_PATH, 'server', 'skin_matte.js'));
const { tattooScore } = require(path.join(RES_PATH, 'server', 'tattoo_score.js'));
const OUTPUT_DIR = path.resolve(path.join(RES_PATH, 'shots'));

try {
    if (!fs.existsSync(OUTPUT_DIR)) fs.mkdirSync(OUTPUT_DIR, { recursive: true });
} catch (err) {
    console.log('^1[uz_AutoShot]^0 Output dir error: ' + err.message);
}

function stripDataUri(b64) {
    if (typeof b64 !== 'string') return b64;
    if (!b64.startsWith('data:')) return b64;
    const comma = b64.indexOf(',');
    return comma === -1 ? b64 : b64.slice(comma + 1);
}

const ACE_RESTRICTED = GetConvar('uz_autoshot_ace_restricted', 'false') === 'true';
const ACE_COMMAND    = GetConvar('uz_autoshot_command', 'shotmaker');
const ACE_NAME       = 'command.' + ACE_COMMAND;

function checkAce(src) {
    if (!ACE_RESTRICTED) return true;
    return IsPlayerAceAllowed(src.toString(), ACE_NAME);
}

function removeChromaKey(pngBuffer, mode) {
    const png = PNG.sync.read(pngBuffer);
    const d = png.data;
    const w = png.width, h = png.height;
    let removed = 0;
    const isMagenta = mode === 'magenta';

    for (let i = 0; i < d.length; i += 4) {
        const r = d[i], g = d[i + 1], b = d[i + 2];
        let keyness = 0;

        if (isMagenta) {
            const rOverG = r - g;
            const bOverG = b - g;
            const minOver = rOverG < bOverG ? rOverG : bOverG;
            const primary = r < b ? r : b;
            if (minOver > 0 && primary > 10) {
                // Soft edge: gradual ramp from 0-20 dominance range
                const edgeSoft = minOver < 20 ? minOver / 20 : 1;
                const primarySoft = primary < 40 ? (primary - 10) / 30 : 1;
                keyness = Math.min(1, (rOverG + bOverG) / (r + b + 1)) * edgeSoft * primarySoft;
            }
        } else {
            const gOverR = g - r;
            const gOverB = g - b;
            const minOver = gOverR < gOverB ? gOverR : gOverB;
            if (minOver > 0 && g > 10) {
                const edgeSoft = minOver < 20 ? minOver / 20 : 1;
                const primarySoft = g < 40 ? (g - 10) / 30 : 1;
                keyness = Math.min(1, (gOverR + gOverB) / (g + 1)) * edgeSoft * primarySoft;
            }
        }

        if (keyness > 0) {
            d[i + 3] = Math.min(d[i + 3], (255 * (1 - keyness) + 0.5) | 0);
            // Despill: remove chroma color bleed from RGB
            if (isMagenta) {
                d[i]     = (r - (r - g) * keyness + 0.5) | 0; // pull R toward G
                d[i + 2] = (b - (b - g) * keyness + 0.5) | 0; // pull B toward G
            } else {
                const cap = r > b ? r : b;
                d[i + 1] = (g - (g - cap) * keyness + 0.5) | 0; // pull G toward max(R,B)
            }
            removed++;
        }
    }

    // Two-pass alpha feather: 5x5 box blur on alpha channel for smooth edges
    const RADIUS = 2;
    const KERNEL = (RADIUS * 2 + 1) * (RADIUS * 2 + 1);
    const totalPx = w * h;
    const src = new Uint8Array(totalPx);

    for (let pass = 0; pass < 2; pass++) {
        for (let i = 0; i < totalPx; i++) src[i] = d[(i << 2) + 3];

        for (let y = RADIUS; y < h - RADIUS; y++) {
            for (let x = RADIUS; x < w - RADIUS; x++) {
                const idx = y * w + x;
                const a = src[idx];
                // Skip interior pixels (all neighbors same alpha)
                if ((a === 0 || a === 255) &&
                    src[idx - 1] === a && src[idx + 1] === a &&
                    src[idx - w] === a && src[idx + w] === a) continue;

                let sum = 0;
                for (let ky = -RADIUS; ky <= RADIUS; ky++) {
                    const rowOff = (y + ky) * w + x;
                    for (let kx = -RADIUS; kx <= RADIUS; kx++) {
                        sum += src[rowOff + kx];
                    }
                }
                d[(idx << 2) + 3] = (sum / KERNEL + 0.5) | 0;
            }
        }
    }

    console.log('^2[uz_AutoShot]^0 Chroma key (' + mode + '): ' + removed + '/' + totalPx + ' pixels removed, edges feathered');
    return PNG.sync.write(png, { colorType: 6 });
}

function resizePNG(pngBuffer, targetW, targetH) {
    const src = PNG.sync.read(pngBuffer);
    if (src.width === targetW && src.height === targetH) return pngBuffer;

    // Center-crop to target aspect ratio first, then resize
    const srcAspect = src.width / src.height;
    const dstAspect = targetW / targetH;

    let cropX = 0, cropY = 0, cropW = src.width, cropH = src.height;
    if (srcAspect > dstAspect) {
        // Source is wider -> crop sides
        cropW = Math.round(src.height * dstAspect);
        cropX = Math.round((src.width - cropW) / 2);
    } else if (srcAspect < dstAspect) {
        // Source is taller -> crop top/bottom
        cropH = Math.round(src.width / dstAspect);
        cropY = Math.round((src.height - cropH) / 2);
    }

    const dst = new PNG({ width: targetW, height: targetH, fill: true });
    const sd = src.data, dd = dst.data;
    const sw = src.width;
    const xRatio = cropW / targetW;
    const yRatio = cropH / targetH;

    // Use area averaging for downscale (sharper), bilinear for upscale
    const isDownscale = cropW > targetW || cropH > targetH;

    if (isDownscale) {
        // Area averaging: each dst pixel = average of all overlapping src pixels
        for (let y = 0; y < targetH; y++) {
            const sy0 = cropY + y * yRatio;
            const sy1 = cropY + (y + 1) * yRatio;
            const iy0 = sy0 | 0;
            const iy1 = Math.min((sy1 | 0) + 1, cropY + cropH);

            for (let x = 0; x < targetW; x++) {
                const sx0 = cropX + x * xRatio;
                const sx1 = cropX + (x + 1) * xRatio;
                const ix0 = sx0 | 0;
                const ix1 = Math.min((sx1 | 0) + 1, cropX + cropW);

                let r = 0, g = 0, b = 0, a = 0, totalW = 0;

                for (let sy = iy0; sy < iy1; sy++) {
                    // Vertical weight: how much of this row overlaps the dst pixel
                    const wy = (sy < sy0 ? 1 - (sy0 - sy) : sy + 1 > sy1 ? sy1 - sy : 1);
                    const rowOff = sy * sw;

                    for (let sx = ix0; sx < ix1; sx++) {
                        // Horizontal weight: how much of this column overlaps
                        const wx = (sx < sx0 ? 1 - (sx0 - sx) : sx + 1 > sx1 ? sx1 - sx : 1);
                        const w = wx * wy;
                        const si = (rowOff + sx) << 2;
                        r += sd[si]     * w;
                        g += sd[si + 1] * w;
                        b += sd[si + 2] * w;
                        a += sd[si + 3] * w;
                        totalW += w;
                    }
                }

                const di = (y * targetW + x) << 2;
                const inv = 1 / totalW;
                dd[di]     = (r * inv + 0.5) | 0;
                dd[di + 1] = (g * inv + 0.5) | 0;
                dd[di + 2] = (b * inv + 0.5) | 0;
                dd[di + 3] = (a * inv + 0.5) | 0;
            }
        }
    } else {
        // Bilinear interpolation for upscale
        const maxCropX = cropX + cropW - 1;
        const maxCropY = cropY + cropH - 1;

        for (let y = 0; y < targetH; y++) {
            const srcY = cropY + y * yRatio;
            const y0 = srcY | 0;
            const y1 = y0 < maxCropY ? y0 + 1 : maxCropY;
            const yf = srcY - y0;
            const yf1 = 1 - yf;
            const rowA = y0 * sw;
            const rowB = y1 * sw;

            for (let x = 0; x < targetW; x++) {
                const srcX = cropX + x * xRatio;
                const x0 = srcX | 0;
                const x1 = x0 < maxCropX ? x0 + 1 : maxCropX;
                const xf = srcX - x0;
                const xf1 = 1 - xf;

                const i00 = (rowA + x0) << 2;
                const i10 = (rowA + x1) << 2;
                const i01 = (rowB + x0) << 2;
                const i11 = (rowB + x1) << 2;
                const di  = (y * targetW + x) << 2;

                const w00 = xf1 * yf1, w10 = xf * yf1, w01 = xf1 * yf, w11 = xf * yf;
                dd[di]     = (sd[i00]     * w00 + sd[i10]     * w10 + sd[i01]     * w01 + sd[i11]     * w11 + 0.5) | 0;
                dd[di + 1] = (sd[i00 + 1] * w00 + sd[i10 + 1] * w10 + sd[i01 + 1] * w01 + sd[i11 + 1] * w11 + 0.5) | 0;
                dd[di + 2] = (sd[i00 + 2] * w00 + sd[i10 + 2] * w10 + sd[i01 + 2] * w01 + sd[i11 + 2] * w11 + 0.5) | 0;
                dd[di + 3] = (sd[i00 + 3] * w00 + sd[i10 + 3] * w10 + sd[i01 + 3] * w01 + sd[i11 + 3] * w11 + 0.5) | 0;
            }
        }
    }

    // Light sharpen on RGB after downscale (3x3 unsharp: center 5, neighbors -1)
    if (isDownscale) {
        const STRENGTH = 0.3;
        for (let y = 1; y < targetH - 1; y++) {
            for (let x = 1; x < targetW - 1; x++) {
                const ci = (y * targetW + x) << 2;
                // Skip fully transparent pixels
                if (dd[ci + 3] === 0) continue;
                const t = (ci - (targetW << 2));     // top row
                const b = (ci + (targetW << 2));     // bottom row
                for (let c = 0; c < 3; c++) {
                    const sharp = 5 * dd[ci + c] - dd[t + c] - dd[b + c] - dd[ci - 4 + c] - dd[ci + 4 + c];
                    const blended = dd[ci + c] + (sharp - dd[ci + c]) * STRENGTH;
                    dd[ci + c] = blended < 0 ? 0 : blended > 255 ? 255 : (blended + 0.5) | 0;
                }
            }
        }
    }

    console.log('^2[uz_AutoShot]^0 Crop+Resize: ' + src.width + 'x' + src.height + ' -> ' + cropW + 'x' + cropH + ' -> ' + targetW + 'x' + targetH + (isDownscale ? ' (area avg + sharpen)' : ' (bilinear)'));
    return PNG.sync.write(dst, { colorType: 6 });
}

const MAX_PAYLOAD_BYTES = 20 * 1024 * 1024;

function processCapture(src,payload) {
    const reject = reason => {
        if (typeof payload?.requestId === 'string') emitNet('uz_autoshot:client:captureSaved',src,payload.requestId,false,reason);
        console.log('[uz_AutoShot] Capture rejected: '+reason);
    };
    if (!checkAce(src)) {
        reject('Missing '+ACE_NAME+' permission');
        return;
    }
    if (!payload || typeof payload !== 'object') return;

    const xFilename  = typeof payload.filename === 'string' ? payload.filename : '';
    const wantFormat = typeof payload.format === 'string' ? payload.format.toLowerCase() : 'png';
    const wantTransp = payload.transparent === true || payload.transparent === '1' || payload.transparent === 1;
    const chromaKey  = typeof payload.chromaKey === 'string' ? payload.chromaKey.toLowerCase() : 'green';
    const wantWidth  = parseInt(payload.width)  || 0;
    const wantHeight = parseInt(payload.height) || 0;
    const imageData  = payload.imageData;

    if (!xFilename || /[\\/]\.\.(?:[\\/]|$)/.test(xFilename) || path.isAbsolute(xFilename)) {
        reject('Invalid capture filename');
        return;
    }
    if (typeof imageData !== 'string' || imageData.length === 0) {
        reject('Empty image data');
        return;
    }
    if (imageData.length > Math.ceil(MAX_PAYLOAD_BYTES * 4 / 3) + 64) {
        reject('Image exceeds 20 MB limit');
        return;
    }

    try {
        let outputData = Buffer.from(stripDataUri(imageData), 'base64');
        if (!outputData || outputData.length === 0) {
            reject('Invalid base64 image');
            return;
        }

        let ext = wantFormat;

        let tattooCandidate;
        if (payload.tattooBaseline) {
            if (typeof payload.tattooBaseline !== 'string' || payload.tattooBaseline.length > Math.ceil(MAX_PAYLOAD_BYTES * 4 / 3) + 64) throw new Error('Invalid tattoo baseline');
            const scoreKey = src + ':' + xFilename;
            const score = tattooScore(outputData, Buffer.from(stripDataUri(payload.tattooBaseline), 'base64'));
            if (payload.firstView) tattooScores.delete(scoreKey);
            if (score === 0 || (tattooScores.has(scoreKey) && tattooScores.get(scoreKey) >= score)) {
                if (payload.lastView && !tattooScores.has(scoreKey)) throw new Error('No visible tattoo in any camera view: ' + xFilename);
                if (payload.requestId) emitNet('uz_autoshot:client:captureSaved',src,payload.requestId,true);
                return;
            }
            tattooCandidate = {scoreKey, score};
        }

        if (payload.flatWhiteReference) {
            if (!/^(male|female)\/tattoo_art_ZONE_[A-Z_]+\//.test(xFilename)) throw Error('Unexpected flat artwork path');
            if (typeof payload.flatWhiteReference !== 'string' || payload.flatWhiteReference.length > Math.ceil(MAX_PAYLOAD_BYTES*4/3)+64) throw Error('Invalid flat artwork reference');
            outputData=recoverSprite(outputData,Buffer.from(stripDataUri(payload.flatWhiteReference),'base64'));
        }
        if (payload.mannequinBaseline) {
            if (typeof payload.mannequinBaseline !== "string" || payload.mannequinBaseline.length > Math.ceil(MAX_PAYLOAD_BYTES * 4 / 3) + 64) throw new Error("Invalid mannequin reference");
            outputData = mannequin(outputData, Buffer.from(stripDataUri(payload.mannequinBaseline), "base64"));
        }
        if (payload.hairBaseline) {
            if (typeof payload.hairBaseline !== 'string' || payload.hairBaseline.length > Math.ceil(MAX_PAYLOAD_BYTES * 4 / 3) + 64) throw new Error('Invalid bald reference');
            outputData = isolateOverlay(outputData, Buffer.from(stripDataUri(payload.hairBaseline),'base64'),18);
        }
        if (payload.skinMaskData) {
            if (typeof payload.skinMaskData !== 'string' || payload.skinMaskData.length > Math.ceil(MAX_PAYLOAD_BYTES * 4 / 3) + 64) throw new Error('Invalid skin matte');
            outputData = (payload.graySkin ? graySkin : removeSkin)(outputData, Buffer.from(stripDataUri(payload.skinMaskData), 'base64'), Math.min(100, Math.max(10, Number(payload.skinThreshold) || 30)));
        }
        if (payload.overlayBaseline) {
            if (typeof payload.overlayBaseline !== 'string' || payload.overlayBaseline.length > Math.ceil(MAX_PAYLOAD_BYTES * 4 / 3) + 64) throw new Error('Invalid overlay baseline');
            outputData = isolateOverlay(outputData, Buffer.from(stripDataUri(payload.overlayBaseline), 'base64'));
        }

        if (wantTransp) {
            try {
                outputData = removeChromaKey(outputData, chromaKey);
                ext = 'png';
            } catch (e) {
                console.log('^3[uz_AutoShot]^0 Chroma key skipped: ' + e.message);
            }
        }

        if (wantWidth > 0 && wantHeight > 0 && ext === 'png') {
            const MAX_DIM = 4096;
            const clampedW = Math.min(Math.max(wantWidth, 16), MAX_DIM);
            const clampedH = Math.min(Math.max(wantHeight, 16), MAX_DIM);
            try {
                outputData = resizePNG(outputData, clampedW, clampedH);
            } catch (e) {
                console.log('^3[uz_AutoShot]^0 Resize skipped: ' + e.message);
            }
        } else if (wantWidth > 0 && wantHeight > 0 && ext !== 'png') {
            console.log('^3[uz_AutoShot]^0 Resize requires PNG format; skipping for ' + ext);
        }

        if (ext === 'png' && payload.hairBaseline && /^(male|female)\/2\//.test(xFilename)) {
            outputData = cleanHairMask(outputData);
        }

        if (tattooCandidate) {
            const image = PNG.sync.read(outputData);
            let visible = 0;
            for (let i = 3; i < image.data.length; i += 4) if (image.data[i] > 20) visible++;
            if (visible < 16) {
                if (payload.lastView && !tattooScores.has(tattooCandidate.scoreKey)) throw new Error('Tattoo capture is empty after processing: ' + xFilename);
                if (payload.requestId) emitNet('uz_autoshot:client:captureSaved',src,payload.requestId,true);
                return;
            }
        }
        const outputPath = path.resolve(path.join(OUTPUT_DIR, xFilename + '.' + ext));
        if (!outputPath.startsWith(OUTPUT_DIR + path.sep)) {
            reject('Image path is outside shots directory');
            return;
        }

        const dir = path.dirname(outputPath);
        if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
        if (ext === 'png') {
            outputData = finalizeImage(outputData, !payload.mannequinBaseline && /^(male|female)\/2\/0(?:_\d+)?$/.test(xFilename), /^(male|female)\/(?:\d+|prop_\d+|overlay_\d+|eyes)\//.test(xFilename));
        }
        // A completed filename is the automatic job checkpoint. Never expose a partial write.
        const temporaryPath=outputPath+'.'+src+'.pending';
        fs.writeFileSync(temporaryPath, outputData);
        fs.renameSync(temporaryPath, outputPath);
        emit('uz_autoshot:server:hostImage',xFilename+'.'+ext);
        if (tattooCandidate) {
            tattooScores.set(tattooCandidate.scoreKey,tattooCandidate.score);
            if(tattooScores.size>10000)tattooScores.delete(tattooScores.keys().next().value);
        }
        if (payload.requestId) emitNet('uz_autoshot:client:captureSaved', src, payload.requestId, true);

        const sizeKB = Math.round(outputData.length / 1024);
        const label = wantTransp ? 'bg removed' : ext;
        console.log('^2[uz_AutoShot]^0 Saved: ' + xFilename + '.' + ext + ' (' + sizeKB + ' KB, ' + label + ')');
    } catch (err) {
        reject(err && err.message ? err.message : 'Image processing failed');
        console.log('^1[uz_AutoShot]^0 Process error: ' + (err && err.message ? err.message : err));
    }
}
onNet('uz_autoshot:server:processCapture',payload=>processCapture(source,payload));
on('uz_autoshot:server:processCaptureLocal',(src,payload)=>processCapture(src,payload));
console.log('[uz_AutoShot] Image processor ready (acknowledged upload v2)');

const previousBuckets = new Map();
onNet('uz_autoshot:server:setBucket', (bucket) => {
    const src = source;
    if (!checkAce(src)) {
        console.log('^1[uz_AutoShot]^0 Refused setBucket: player ' + src + ' lacks ' + ACE_NAME);
        return;
    }
    if (!Number.isInteger(bucket) || bucket < 0) return;
    if (!previousBuckets.has(src)) previousBuckets.set(src, GetPlayerRoutingBucket(src.toString()));
    const base = Number(GetConvar('uz_autoshot_bucket_base','700000'));
    const studioBucket = (Number.isSafeInteger(base) && base > 0 && base < 2000000000 ? base : 700000) + Number(src);
    SetPlayerRoutingBucket(src.toString(), studioBucket);
    console.log('^2[uz_AutoShot]^0 Player ' + src + ' -> studio bucket ' + studioBucket);
});

onNet('uz_autoshot:server:resetBucket', () => {
    const src = source;
    if (!checkAce(src)) {
        console.log('^1[uz_AutoShot]^0 Refused resetBucket: player ' + src + ' lacks ' + ACE_NAME);
        return;
    }
    if (!previousBuckets.has(src)) return;
    SetPlayerRoutingBucket(src.toString(), previousBuckets.get(src));
    previousBuckets.delete(src);
    console.log('^2[uz_AutoShot]^0 Player ' + src + ' -> bucket 0');
});
on('playerDropped', () => previousBuckets.delete(source));
