const {chromium}=require('../../../[standalone]/illenium-appearance/web/node_modules/@playwright/test');
const fs=require('node:fs');const path=require('node:path');const assert=require('node:assert/strict');
(async()=>{
const browser=await chromium.launch({headless:true,channel:'chrome'});
const page=await browser.newPage({viewport:{width:1920,height:1080}});
const errors=[];page.on('pageerror',e=>errors.push(e.message));
await page.route('**/*',async route=>{
 const u=new URL(route.request().url());
 const roots={'cfx-nui-shift_idcard':path.resolve(__dirname,'..'),'cfx-nui-shift_accesscard':path.resolve(__dirname,'../../shift_accesscard'),'cfx-nui-mugshotbase64':path.resolve(__dirname,'../../../[standalone]/MugShotBase64')};
 if(roots[u.hostname]){const file=path.join(roots[u.hostname],decodeURIComponent(u.pathname));if(fs.existsSync(file))return route.fulfill({path:file});}
 if(u.hostname==='shift_idcard')return route.fulfill({json:1});
 return route.abort();
});
await page.addInitScript(()=>{window.GetParentResourceName=()=> 'shift_idcard';});
await page.goto('https://cfx-nui-shift_idcard/web/index.html');
await page.waitForFunction(()=>!!window.ShiftPortrait);
await page.evaluate(()=>{
 for(const color of ['rgba(92,25,31,.4)','rgb(92,25,31)']) {
  const c=document.createElement('canvas');c.width=100;c.height=140;
  const x=c.getContext('2d');x.fillStyle=color;x.fillRect(0,20,100,120);
  x.fillStyle='#c4a56b';x.fillRect(30,30,40,70);x.fillStyle='#376082';x.fillRect(10,100,80,40);
  x.fillStyle=color;x.fillRect(45,60,5,5);
  const result=ShiftPortrait.clean(c), pixels=result.getContext('2d');
  if(result.width!==80 || result.height!==110)throw Error('Tinted matte not cropped');
  if(pixels.getImageData(0,0,1,1).data[3]!==0)throw Error('Tinted matte remained');
  if(pixels.getImageData(35,30,1,1).data[3]===0)throw Error('Interior colored detail erased');
 }
});
const photo=await page.evaluate(()=>{
 const c=document.createElement('canvas');c.width=100;c.height=140;const x=c.getContext('2d');
 x.fillStyle='#999';x.fillRect(0,20,100,120);x.fillStyle='#563d31';x.fillRect(30,30,40,70);x.fillStyle='#24527a';x.fillRect(10,100,80,40);
 // A gray detail inside the figure must survive matte removal.
 x.fillStyle='#999';x.fillRect(45,60,5,5);
 const cleaned=ShiftPortrait.clean(c);const p=cleaned.getContext('2d');
 if(cleaned.width!==80 || cleaned.height!==110)throw Error('Incorrect transparent crop');
 if(p.getImageData(0,0,1,1).data[3]!==0)throw Error('Matte remained');
 if(p.getImageData(35,30,1,1).data[3]!==255)throw Error('Interior gray erased');
 return c.toDataURL();
});
const data={mugShot:photo,firstname:'Åse',lastname:'Ødegård',sex:'K/F',birthdate:'1981-01-22',documentNumber:'549271914',issued:'11.09.2026',expires:'11.09.2036',citizenid:'TEST123',height:175,nationality:'NOR'};
for(const type of ['id_card','driver_license']){
 await page.evaluate(d=>window.postMessage({type:'playerData',playerData:d},'*'),{...data,cardtype:type});
 await page.waitForFunction(()=>document.querySelector('.portrait').naturalHeight===110);
 await page.evaluate(()=>document.fonts.ready);
 const dims=await page.evaluate(()=>{const img=document.querySelector('.portrait'),field=document.querySelector('.id-fields,.license-fields');return {img:img.getBoundingClientRect().toJSON(),field:field.getBoundingClientRect().toJSON(),fit:getComputedStyle(img).objectFit,font:getComputedStyle(document.querySelector('.signature')).fontFamily};});
 assert.equal(dims.fit,'contain');if(type==='id_card')assert.ok(Math.abs(dims.img.height-dims.field.height)<2);else assert.ok(dims.img.height>110);assert.ok(dims.font.includes('Caveat'));
 if(type==='id_card')assert.ok((await page.textContent('body')).includes('Høgd'));
 await page.screenshot({path:path.join(__dirname,type+'-review.png')});
 await page.keyboard.press('Escape');assert.equal(await page.locator('#um-idcard').evaluate(e=>getComputedStyle(e).visibility),'hidden');
}
await page.evaluate(d=>window.postMessage({type:'externalDocument',document:{action:'showCertificate',certificate:{photoUrl:d,firstName:'Åse',lastName:'Ødegård',serviceNumber:'M935',serial:'POL-2026-22',departmentLabel:'Politiet'},closeKey:'Backspace'}},'*'),photo);
const frame=page.frameLocator('iframe');await frame.locator('#cert-badge-number').waitFor();
await page.waitForTimeout(200);
assert.equal(await frame.locator('#cert-badge-number').textContent(),'M935');
assert.equal(await frame.locator('#overlay').evaluate(e=>getComputedStyle(e).backgroundColor),'rgba(0, 0, 0, 0)');
await page.screenshot({path:path.join(__dirname,'certificate-review.png')});
await frame.locator('#cert').click();assert.ok(await frame.locator('#cert').evaluate(e=>e.classList.contains('flipped')));
await page.keyboard.press('Escape');await page.waitForTimeout(100);assert.equal(await page.locator('iframe').count(),0);
// An old timer must not close a subsequently displayed document.
await page.evaluate(d=>window.postMessage({type:'externalDocument',document:{action:'show',card:{photoUrl:d,serial:'ACCESS-1'},autoCloseMs:250}},'*'),photo);
await page.waitForTimeout(80);
await page.evaluate(d=>window.postMessage({type:'playerData',playerData:{...d,cardtype:'id_card'}},'*'),data);
await page.waitForTimeout(300);
assert.equal(await page.locator('#um-idcard').evaluate(e=>getComputedStyle(e).visibility),'visible');
assert.deepEqual(errors,[]);await browser.close();console.log('PASS: matte removal, preserved interior detail, crop, portrait proportions, Norwegian label, local signature font, shared viewer, flip and close');
})().catch(e=>{console.error(e);process.exit(1)});

