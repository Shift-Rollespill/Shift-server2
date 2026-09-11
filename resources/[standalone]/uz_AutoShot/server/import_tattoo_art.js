// Import original exported tattoo textures. No photographed skin is accepted as
// an automatic fallback. Run: node server/import_tattoo_art.js <PNG directory>
// Optional mapping file: {"TAT_AR_000":"relative/path.png", "hashName":"file.png"}.
const fs = require('node:fs');
const path = require('node:path');
const {PNG} = require('pngjs');
function importArt(source, aliases = {}, root = path.resolve(__dirname, '..')) {
    source = fs.realpathSync(source);
    const index = new Map();
    function scan(dir) {
        for (const entry of fs.readdirSync(dir, {withFileTypes:true})) {
            if (entry.isSymbolicLink()) continue;
            const file = path.join(dir, entry.name);
            if (entry.isDirectory()) scan(file);
            else if (/\.png$/i.test(entry.name)) {
                const key = path.basename(entry.name, path.extname(entry.name)).toLowerCase();
                index.set(key, index.has(key) ? null : file);
            }
        }
    }
    scan(source);
    const catalog = fs.readFileSync(path.join(root,'../illenium-appearance/shared/tattoos.lua'),'utf8');
    const report = {imported:[], missing:[], invalid:[]};
    for (const match of catalog.matchAll(/\{\s*name\s*=\s*"([^"]+)"([\s\S]*?)\}/g)) {
        const name = match[1], block = match[2];
        const zone = block.match(/zone\s*=\s*"([^"]+)"/)?.[1];
        if (!/^ZONE_[A-Z_]+$/.test(zone || '') || !/^[\w-]+$/.test(name)) continue;
        for (const gender of ['male','female']) {
            const hash = block.match(new RegExp('hash'+(gender==='male'?'Male':'Female')+'\\s*=\\s*"([^"]*)"'))?.[1];
            if (!hash) continue;
            const alias = aliases[hash] || aliases[name];
            const file = alias ? path.resolve(source,alias) : index.get(hash.toLowerCase()) || index.get(name.toLowerCase());
            const key = gender+'/'+name;
            if (!file) { report.missing.push(key); continue; }
            try {
                const real = fs.realpathSync(file);
                if (!real.startsWith(source+path.sep)) throw Error('Source outside supplied directory');
                const bytes = fs.readFileSync(real), image = PNG.sync.read(bytes);
                if (image.width<2 || image.height<2 || image.width>4096 || image.height>4096) throw Error('Invalid dimensions');
                let visible = false, transparent = false;
                for(let i=3;i<image.data.length;i+=4) {visible ||= image.data[i]>0; transparent ||= image.data[i]===0;}
                if (!visible || !transparent) throw Error('Expected original motif with transparent background');
                const output = path.join(root,'shots',gender,'tattoo_art_'+zone,name+'.png');
                fs.mkdirSync(path.dirname(output),{recursive:true});
                fs.copyFileSync(real,output);
                report.imported.push(key);
            } catch(error) {report.invalid.push({key,error:error.message});}
        }
    }
    fs.writeFileSync(path.join(root,'tattoo-import-report.json'),JSON.stringify(report,null,2));
    return report;
}
if (require.main === module) {
    if (!process.argv[2]) {console.error('Usage: node server/import_tattoo_art.js <PNG directory> [mapping.json]');process.exitCode=1;}
    else {const r=importArt(process.argv[2],process.argv[3]?JSON.parse(fs.readFileSync(process.argv[3],'utf8')):{});console.log(`Imported ${r.imported.length}; missing ${r.missing.length}; invalid ${r.invalid.length}. See tattoo-import-report.json.`);if(r.invalid.length)process.exitCode=1;}
}
module.exports = {importArt};
