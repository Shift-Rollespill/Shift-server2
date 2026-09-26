// Requires Playwright; tests the production build with mocked FiveM NUI messages.
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../web');
const calls = [];
const server = http.createServer((req, res) => {
  const url = decodeURIComponent(req.url.split('?')[0]);
  const file = path.resolve(root, '.' + (url === '/' ? '/build/index.html' : url.startsWith('/assets/') ? '/build' + url : url));
  if (!file.startsWith(root + path.sep) || !fs.existsSync(file)) { res.writeHead(404); return res.end(); }
  res.setHeader('Content-Type', ({ '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.png': 'image/png' })[path.extname(file)] || 'application/octet-stream');
  fs.createReadStream(file).pipe(res);
});
(async () => {
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const browser = await chromium.launch({ headless: true, executablePath: process.env.CHROME_PATH || undefined });
  try {
    const page = await browser.newPage({ viewport: { width: 1600, height: 1000 }, deviceScaleFactor: 1 });
    const errors = [];
    page.on('pageerror', err => errors.push(err.message));
    await page.addInitScript(() => { window.invokeNative = () => {}; window.GetParentResourceName = () => 'ox_inventory'; });
    await page.route('https://ox_inventory/**', async route => {
      calls.push({ name: route.request().url().split('/').pop(), data: route.request().postDataJSON() });
      await route.fulfill({ contentType: 'application/json', body: 'true' });
    });
    const origin = `http://127.0.0.1:${server.address().port}`;
    await page.goto(origin);
    await page.waitForTimeout(500);
    await page.evaluate(origin => {
      const items = {
        'box_ammo-9': { label: 'Ammunisjonsboks: 9 mm (35)', stack: true, close: false, image: `${origin}/images/ammo_box_35.png` },
        'ammo-9': { label: '9 mm', stack: true, close: true, image: `${origin}/images/ammo-9.png` },
        magazine_combatpistol: { label: 'Magasin: Combat Pistol (12)', stack: false, close: false, magazine: true, capacity: 12, ammoName: 'ammo-9', image: `${origin}/images/at_clip_extended.png` },
      };
      const inventory = { id: 1, type: 'player', label: 'Politibetjent', slots: 25, maxWeight: 30000, weight: 625,
        items: [
          { name: 'box_ammo-9', slot: 1, count: 1, weight: 275, metadata: {} },
          { name: 'ammo-9', slot: 2, count: 35, weight: 245, metadata: {} },
          { name: 'magazine_combatpistol', slot: 3, count: 1, weight: 100, metadata: { ammo: 0, capacity: 12 } },
        ] };
      window.postMessage({ action: 'init', data: { items, locale: { ui_ammo: 'patroner' }, leftInventory: inventory, imagepath: `${origin}/images` } });
      window.postMessage({ action: 'setupInventory', data: { leftInventory: inventory, rightInventory: { id: 'newdrop', type: 'newdrop', label: 'Bakken', slots: 25, items: [], maxWeight: 30000 } } });
    }, origin);
    await page.getByText('0/12', { exact: true }).first().waitFor();
    await page.waitForTimeout(600); // Wait for the panel's opening/3D slide animation before dragging.
    const slots = page.locator('.inventory-slot');
    const ammo = slots.filter({ has: page.locator('.inventory-slot-label-text', { hasText: /^9 mm$/ }) }).first();
    const magazine = slots.filter({ hasText: '0/12' }).first();
    const a = await ammo.boundingBox(), b = await magazine.boundingBox();
    assert(a && b);
    await page.mouse.move(a.x + a.width / 2, a.y + a.height / 2);
    await page.mouse.down();
    await page.mouse.move(a.x + a.width / 2 + 12, a.y + a.height / 2 + 12, { steps: 4 });
    await page.waitForTimeout(150);
    await page.mouse.move(b.x + b.width / 2, b.y + b.height / 2, { steps: 10 });
    await page.mouse.up();
    await page.waitForTimeout(250);
    assert(calls.some(call => call.name === 'fillMagazine' && call.data.fromSlot === 2 && call.data.toSlot === 3 && call.data.count === 35), 'Dragging rounds must request a fill');
    assert(!calls.some(call => call.name === 'swapItems'), 'Filling must not optimistically swap the items');
    await page.evaluate(() => window.postMessage({ action: 'magazineProgress', data: { active: true, slots: [2, 3], duration: 5400, label: 'Laster inn patroner' } }));
    await page.waitForTimeout(1800);
    assert.equal(await page.locator('.magazine-item-progress').count(), 2);
    assert.equal(await page.locator('.magazine-progress-fill').first().evaluate(el => getComputedStyle(el).stroke), 'rgb(0, 180, 200)');
    const screenshot = process.env.MAGAZINE_SCREENSHOT;
    if (screenshot) await page.screenshot({ path: screenshot });
    await page.getByRole('button', { name: 'Avbryt lading' }).first().click();
    assert(calls.some(call => call.name === 'cancelMagazine'));
    await page.evaluate(() => window.postMessage({ action: 'magazineProgress', data: { active: false, slots: [] } }));
    await page.waitForTimeout(100);
    assert.equal(await page.locator('.magazine-item-progress').count(), 0);
    assert.deepEqual(errors, []);
    console.log('PASS production UI: drag-to-fill, no slot swap, ammo count, two blue circles, cancellation, no browser errors');
  } finally { await browser.close(); server.close(); }
})().catch(error => { console.error(error); server.close(); process.exitCode = 1; });
