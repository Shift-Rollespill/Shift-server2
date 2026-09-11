import {test,expect} from '@playwright/test';
test.beforeEach(async({page})=>{await page.goto('/?preview');await expect(page.getByRole('button',{name:'CLOTHING',exact:true})).toBeVisible();});
test('reference sections keep face and skin edits separate and preserve variation',async({page})=>{
 await page.getByRole('button',{name:'FACE & BODY',exact:true}).click();
 for(const name of ['BODY TYPE','CHARACTER PRESETS','FACE','EYE COLOR','SKIN','VARIATION']) await expect(page.locator('.menu-list').getByRole('button',{name,exact:true})).toBeVisible();
 await page.locator('.menu-list').getByRole('button',{name:'FACE',exact:true}).click();
 await page.locator('.parent-grid button').nth(3).click();
 await expect.poll(()=>page.evaluate(()=>window.appearanceCalls.filter(x=>x.event==='appearance_change_head_blend').at(-1)?.data.shapeFirst)).toBe(3);
 await page.locator('.icon-rail').getByRole('button',{name:'SKIN',exact:true}).click();
 await page.locator('.parent-grid button').nth(5).click();
 await expect.poll(()=>page.evaluate(()=>window.appearanceCalls.filter(x=>x.event==='appearance_change_head_blend').at(-1)?.data)).toMatchObject({shapeFirst:3,skinFirst:5});
 await page.locator('.icon-rail').getByRole('button',{name:'VARIATION',exact:true}).click();
 await expect(page.getByText('GENETIC VARIATION',{exact:true})).toBeVisible();
 await page.screenshot({path:'test-results/reference-face.png'});
});
test('overlay cards select styles while opacity remains adjustable',async({page})=>{
 await page.locator('.top-nav').getByRole('button',{name:'OVERLAYS',exact:true}).click();
 await page.getByRole('button',{name:'BLEMISHES',exact:true}).click();
 await page.locator('.left-panel [data-tile]').filter({hasText:'BLEMISHES #3'}).click();
 await expect.poll(()=>page.evaluate(()=>window.appearanceCalls.filter(x=>x.event==='appearance_change_head_overlay').at(-1)?.data.blemishes)).toMatchObject({style:3,opacity:1});
 await expect(page.getByRole('slider',{name:'OPACITY',exact:true})).toBeVisible();
 await page.screenshot({path:'test-results/reference-overlays.png'});
});
test('texture choice remains separate and confirm uses the reference dialog',async({page})=>{
 await page.getByRole('button',{name:'CLOTHING',exact:true}).click();
 await page.getByRole('button',{name:'TOPS',exact:true}).click();
 await page.locator('.left-panel [data-tile]').filter({hasText:/Top #5(?: |$)/}).click();
 await page.locator('.right-panel [data-tile]').filter({hasText:'TEXTURE #3'}).click();
 await expect.poll(()=>page.evaluate(()=>window.appearanceCalls.filter(x=>x.event==='appearance_change_component').at(-1)?.data)).toEqual({component_id:11,drawable:5,texture:3});
 await page.keyboard.press('Tab');
 await expect(page.getByRole('dialog')).toBeVisible();
 await expect(page.getByText('ARE YOU SURE?',{exact:true})).toBeVisible();
 await page.screenshot({path:'test-results/reference-confirm.png'});
});
