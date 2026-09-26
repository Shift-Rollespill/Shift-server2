// One-off cleanup: delete texture-variant (_N.png, N>=1) shots in "matte" (skin-diff)
// categories that were captured while client.lua's since-reverted mask-reuse bug was
// live (>= CUTOFF). Their skinMaskData reference was a mismatched texture, so the
// diff (server/skin_matte.js removeSkin/graySkin) spuriously wiped real garment
// pixels. Texture-0 files never used that path and are never touched here.
const fs = require('fs');
const path = require('path');
const { PNG } = require('pngjs');

const ROOT = process.argv[2];
const CUTOFF = new Date('2026-09-14T00:00:00').getTime();
const DRY_RUN = process.argv.includes('--dry-run');

const AT_RISK = new Set(['1','3','4','5','6','7','8','9','10','11','prop_6','prop_7']);

function opaqueRatio(buf) {
  const png = PNG.sync.read(buf);
  const total = png.width * png.height;
  let opaque = 0;
  const d = png.data;
  for (let i = 3; i < d.length; i += 4) if (d[i] > 20) opaque++;
  return opaque / total;
}

function walk(dir, out) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) { walk(full, out); continue; }
    out.push(full);
  }
}

const files = [];
walk(ROOT, files);

let deleted = 0, keptOld = 0, bytesDeleted = 0;
const ratiosDeleted = [], ratiosKept = [];
const deletedList = [];

for (const full of files) {
  const base = path.basename(full);
  const m = base.match(/^(\d+)_(\d+)\.png$/i);
  if (!m) continue;
  const parent = path.basename(path.dirname(full));
  if (!AT_RISK.has(parent)) continue;

  const stat = fs.statSync(full);
  const isNew = stat.mtimeMs >= CUTOFF;

  let ratio = null;
  const basePath = path.join(path.dirname(full), m[1] + '.png');
  try {
    if (fs.existsSync(basePath)) {
      const bOpaque = opaqueRatio(fs.readFileSync(basePath));
      if (bOpaque > 0.005) ratio = opaqueRatio(fs.readFileSync(full)) / bOpaque;
    }
  } catch (e) {}

  if (isNew) {
    deleted++;
    bytesDeleted += stat.size;
    if (ratio != null) ratiosDeleted.push(ratio);
    deletedList.push(path.relative(ROOT, full).replace(/\\/g, '/') + (ratio != null ? '  relRatio=' + (ratio * 100).toFixed(1) + '%' : ''));
    if (!DRY_RUN) fs.unlinkSync(full);
  } else {
    keptOld++;
    if (ratio != null) ratiosKept.push(ratio);
  }
}

function stats(arr, label) {
  if (!arr.length) { console.log(label, 'n=0'); return; }
  arr.sort((a, b) => a - b);
  const pct = p => arr[Math.min(arr.length - 1, Math.floor(arr.length * p))];
  console.log(label, 'n=' + arr.length,
    'min=' + (arr[0] * 100).toFixed(1) + '%',
    'p10=' + (pct(0.1) * 100).toFixed(1) + '%',
    'median=' + (pct(0.5) * 100).toFixed(1) + '%',
    'p90=' + (pct(0.9) * 100).toFixed(1) + '%',
    'max=' + (arr[arr.length - 1] * 100).toFixed(1) + '%');
}

console.log((DRY_RUN ? '[DRY RUN] ' : '') + 'Deleted (>= cutoff, at-risk category, texture>0):', deleted, ' bytes=' + (bytesDeleted / 1024 / 1024).toFixed(1) + 'MB');
console.log('Kept (< cutoff, pre-bug):', keptOld);
stats(ratiosDeleted, 'relRatio among DELETED set:');
stats(ratiosKept, 'relRatio among KEPT (old) set:');

fs.writeFileSync(path.join(__dirname, 'deleted-files-report.txt'), deletedList.join('\n'));
console.log('Full list written to deleted-files-report.txt');
