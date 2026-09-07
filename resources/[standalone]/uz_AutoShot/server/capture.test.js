const test=require('node:test');
const assert=require('node:assert/strict');
const {PNG}=require('pngjs');
const {removeSkin,isolateOverlay}=require('./skin_matte');
const {tattooScore}=require('./tattoo_score');
function png(color,width=9,height=9){const p=new PNG({width,height});for(let i=0;i<p.data.length;i+=4)p.data.set(color,i);return p;}
test('skin matte removes changing skin while preserving unchanged garment color',()=>{
 const a=png([30,50,90,255]),b=png([30,50,90,255]);a.data.set([195,149,115,255],(4*9+4)*4);b.data.set([64,40,31,255],(4*9+4)*4);
 const result=PNG.sync.read(removeSkin(PNG.sync.write(a),PNG.sync.write(b)));
 assert.equal(result.data[(4*9+4)*4+3],0);assert.deepEqual([...result.data.subarray(0,4)],[30,50,90,255]);
});
test('skin matte rejects mismatched camera buffers',()=>{assert.throws(()=>removeSkin(PNG.sync.write(png([0,0,0,255])),PNG.sync.write(png([0,0,0,255],4,4))),/resolution/);});
test('overlay extraction keeps the changed eyebrow and removes the supporting face',()=>{
 const base=png([180,140,110,255]),overlay=png([180,140,110,255]);overlay.data.set([20,15,10,255],(4*9+4)*4);
 const result=PNG.sync.read(isolateOverlay(PNG.sync.write(overlay),PNG.sync.write(base)));
 assert.equal(result.data[3],0);assert.equal(result.data[(4*9+4)*4+3],255);
});
test('tattoo angle score chooses a visible tattoo over an empty body view',()=>{
 const base=png([200,160,140,255]),visible=png([200,160,140,255]);visible.data.set([20,20,20,255],(4*9+4)*4);
 const original=PNG.sync.write(base);assert.equal(tattooScore(original,original),0);assert.ok(tattooScore(PNG.sync.write(visible),original)>0);
});
