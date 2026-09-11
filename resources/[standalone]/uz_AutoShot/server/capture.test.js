const test=require('node:test');
const assert=require('node:assert/strict');
const {PNG}=require('pngjs');
const {removeSkin,isolateOverlay}=require('./skin_matte');
const {tattooScore}=require('./tattoo_score');
test('border cleanup removes a tiny studio fragment and preserves the main item',()=>{
 const p=new PNG({width:100,height:100});
 for(let y=20;y<100;y++)for(let x=30;x<70;x++)p.data.set([80,90,100,255],(y*100+x)*4);
 for(let y=98;y<100;y++)for(let x=5;x<8;x++)p.data.set([80,90,100,255],(y*100+x)*4);
 const out=PNG.sync.read(require('./skin_matte').finalizeImage(PNG.sync.write(p),false,true));
 assert.equal(out.data[(99*100+6)*4+3],0);
 assert.equal(out.data[(99*100+50)*4+3],255);
});
test('gray skin does not spill onto adjacent skin-colored mask material',()=>{
 const a=png([190,140,120,255]),b=png([190,140,120,255]);
 b.data.set([60,35,25,255],(4*9+4)*4);
 const out=PNG.sync.read(require('./skin_matte').graySkin(PNG.sync.write(a),PNG.sync.write(b)));
 assert.equal(out.data[(4*9+4)*4],out.data[(4*9+4)*4+1]);
 assert.deepEqual([...out.data.subarray((4*9+5)*4,(4*9+5)*4+4)],[190,140,120,255]);
});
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

test('hair comparison removes the entire unchanged face and neck, preserving the hairstyle',()=>{
 const {isolateOverlay}=require('./skin_matte');
 const base=new PNG({width:12,height:12});
 for(let y=0;y<12;y++)for(let x=0;x<12;x++){const i=(y*12+x)*4;base.data[i]=190;base.data[i+1]=145;base.data[i+2]=120;base.data[i+3]=255;}
 const hair=PNG.sync.read(PNG.sync.write(base));
 for(let y=0;y<3;y++)for(let x=2;x<10;x++){const i=(y*12+x)*4;hair.data[i]=20;hair.data[i+1]=20;hair.data[i+2]=20;}
 const result=PNG.sync.read(isolateOverlay(PNG.sync.write(hair),PNG.sync.write(base),18));
 for(let y=3;y<12;y++)for(let x=0;x<12;x++)assert.equal(result.data[(y*12+x)*4+3],0);
 assert.equal(result.data[(1*12+5)*4+3],255);
});

test('hair cleanup removes detached facial fragments but preserves long strands and soft edges',()=>{
 const {cleanHairMask}=require('./skin_matte');
 const p=png([0,0,0,0],100,100);
 function rect(x,y,w,h,alpha=255){for(let yy=y;yy<y+h;yy++)for(let xx=x;xx<x+w;xx++)p.data.set([30,25,20,alpha],(yy*100+xx)*4);}
 rect(25,10,50,10);rect(25,20,5,65);rect(70,20,5,65); // scalp and long sides
 rect(40,33,20,3);rect(40,42,5,3);rect(55,42,5,3);rect(45,60,10,3);
 rect(40,9,1,1,10);rect(50,61,1,1,10);
 const out=PNG.sync.read(cleanHairMask(PNG.sync.write(p)));
 const alpha=(x,y)=>out.data[(y*100+x)*4+3];
 assert.equal(alpha(50,15),255);assert.equal(alpha(27,80),255);assert.equal(alpha(72,80),255);
 assert.equal(alpha(40,9),10);
 for(const [x,y] of [[45,34],[42,43],[57,43],[48,61],[50,61]])assert.equal(alpha(x,y),0);
});

test('hair cleanup handles an empty bald image',()=>{
 const {cleanHairMask}=require('./skin_matte');
 const out=PNG.sync.read(cleanHairMask(PNG.sync.write(png([0,0,0,0]))));
 assert.ok(out.data.every(v=>v===0));
});

test('final output erases hidden face colors without altering visible hair or tattoo skin',()=>{
 const {finalizeImage}=require('./skin_matte');const p=png([190,140,120,0]);p.data.set([20,30,40,120],0);
 const out=PNG.sync.read(finalizeImage(PNG.sync.write(p)));
 assert.deepEqual([...out.data.subarray(0,4)],[20,30,40,120]);assert.ok(out.data.subarray(4).every(v=>v===0));
});
test('bald reference output removes even opaque blinking eye remnants',()=>{
 const {finalizeImage}=require('./skin_matte');const out=PNG.sync.read(finalizeImage(PNG.sync.write(png([180,140,120,255])),true));
 assert.ok(out.data.every(v=>v===0));
});

test('mannequin makes bare skin neutral without removing it or recoloring accessories',()=>{
 const {mannequin}=require('./skin_matte');const reference=png([190,140,120,255]),primary=png([190,140,120,255]);
 primary.data.set([10,180,240,255],0);
 const out=PNG.sync.read(mannequin(PNG.sync.write(primary),PNG.sync.write(reference)));
 assert.deepEqual([...out.data.subarray(0,4)],[10,180,240,255]);
 assert.equal(out.data[4],out.data[5]);assert.equal(out.data[5],out.data[6]);assert.equal(out.data[7],255);
 const bald=PNG.sync.read(mannequin(PNG.sync.write(reference),PNG.sync.write(reference)));
 assert.equal(bald.data[3],255);
});
test('hand skin becomes gray while unchanged colored gloves stay colored',()=>{
 const {graySkin}=require('./skin_matte');const first=png([190,140,120,255]),second=png([70,40,30,255]);
 for(let y=0;y<4;y++)for(let x=0;x<4;x++){first.data.set([0,130,220,255],(y*9+x)*4);second.data.set([0,130,220,255],(y*9+x)*4);}
 const out=PNG.sync.read(graySkin(PNG.sync.write(first),PNG.sync.write(second)));
 assert.deepEqual([...out.data.subarray(0,4)],[0,130,220,255]);
 const i=(8*9+8)*4;assert.equal(out.data[i],out.data[i+1]);assert.equal(out.data[i+3],255);
});

test('flat artwork recovers transparency while retaining black, white and colored ink',()=>{
 const {recoverSprite}=require('./skin_matte');const black=png([0,0,0,255]),white=png([255,255,255,255]);
 for(let i=0;i<20;i++){black.data.set([0,0,0,255],i*4);white.data.set([0,0,0,255],i*4);}
 black.data.set([255,255,255,255],0);white.data.set([255,255,255,255],0);
 black.data.set([100,25,0,255],4);white.data.set([227,152,127,255],4);
 const out=PNG.sync.read(recoverSprite(PNG.sync.write(black),PNG.sync.write(white)));
 assert.deepEqual([...out.data.subarray(0,4)],[255,255,255,255]);
 assert.deepEqual([...out.data.subarray(8,12)],[0,0,0,255]);
 assert.equal(out.data[7],128);assert.ok(Math.abs(out.data[4]-200)<=1);
 assert.deepEqual([...out.data.subarray(80,84)],[0,0,0,0]);
 assert.throws(()=>recoverSprite(PNG.sync.write(png([0,0,0,255])),PNG.sync.write(png([255,255,255,255]))),/empty/);
});
