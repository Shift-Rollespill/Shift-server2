// Reservations are transient; completed PNG files are the durable checkpoint.
// FiveM server scripts share a global lexical scope. Keep these names private.
(() => {
const fs = require('fs');
const path = require('path');
const root = path.join(GetResourcePath(GetCurrentResourceName()), 'shots');
const claims = new Map();
onNet('uz_autoshot:server:claimPhoto', (id, name) => {
    const src = Number(source);
    const reply = status => emitNet('uz_autoshot:client:photoClaim', src, id, status);
    if (GetConvar('uz_autoshot_ace_restricted','false') === 'true' &&
        !IsPlayerAceAllowed(String(src),'command.'+GetConvar('uz_autoshot_command','shotmaker'))) return reply('denied');
    if (typeof id !== 'string' || id.length > 80 || typeof name !== 'string' ||
        !/^(male|female)\/(\d+|prop_\d+|overlay_\d+|eyes|tattoo_art_ZONE_[A-Z_]+)\/[A-Za-z0-9_-]+$/.test(name)) return reply('denied');
    const file = path.join(root, name+'.png');
    try {
        if (fs.existsSync(file) && fs.statSync(file).size > 32) return reply('complete');
    } catch (error) {
        console.log('[uz_AutoShot] Cannot inspect photo '+name+': '+error.message);
        return reply('storage-error');
    }
    const claim = claims.get(name);
    if (claim && claim.src !== src && claim.until > Date.now()) return reply('busy');
    claims.set(name, {src, until:Date.now()+15*60*1000});
    reply('capture');
});
onNet('uz_autoshot:server:releasePhotos', () => {
    const src=Number(source);
    for (const [name,claim] of claims) if(claim.src===src) claims.delete(name);
});
on('playerDropped', () => {
    const src=Number(source);
    for (const [name,claim] of claims) if(claim.src===src) claims.delete(name);
});
})();
