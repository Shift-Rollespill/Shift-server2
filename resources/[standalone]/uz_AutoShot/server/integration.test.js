const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs'),os=require('node:os'),path=require('node:path'),vm=require('node:vm');
const {PNG}=require('pngjs');
for (const restricted of [true,false]) test('capture server access, uploads and bucket restoration (restricted='+restricted+')',()=>{
 const directory=fs.mkdtempSync(path.join(os.tmpdir(),'appearance-capture-test-'));
 const handlers={},replies=[],buckets=[];let allowed=false;
 const context={emit:()=>{},source:42,Buffer,console:{log(){}},GetCurrentResourceName:()=> 'uz_AutoShot',GetResourcePath:()=>directory,GetConvar:(key,fallback)=>key==='uz_autoshot_ace_restricted'?String(restricted):fallback,IsPlayerAceAllowed:()=>allowed,onNet:(name,fn)=>handlers[name]=fn,on:(name,fn)=>handlers[name]=fn,emitNet:(...args)=>replies.push(args),GetPlayerRoutingBucket:()=>27,SetPlayerRoutingBucket:(source,bucket)=>buckets.push(bucket),require:id=>['skin_matte.js','tattoo_score.js'].includes(path.basename(id))?require(path.join(__dirname,path.basename(id))):require(id)};
 vm.runInNewContext(fs.readFileSync(path.join(__dirname,'server.js'),'utf8'),context);
 const png=new PNG({width:4,height:4});png.data.fill(255);
 const payload={filename:'male/11/5',imageData:'data:image/png;base64,'+PNG.sync.write(png).toString('base64'),format:'png',requestId:'test'};
 handlers['uz_autoshot:server:processCapture'](payload);
 assert.equal(fs.existsSync(path.join(directory,'shots','male','11','5.png')),!restricted);
 allowed=true;handlers['uz_autoshot:server:processCapture'](payload);
 assert.equal(fs.existsSync(path.join(directory,'shots','male','11','5.png')),true);
 assert.deepEqual(replies.at(-1),['uz_autoshot:client:captureSaved',42,'test',true]);
 handlers['uz_autoshot:server:processCapture']({...payload,filename:'../outside'});
 assert.equal(fs.existsSync(path.join(directory,'outside.png')),false);
 handlers['uz_autoshot:server:setBucket'](999);handlers['uz_autoshot:server:setBucket'](999);handlers['uz_autoshot:server:resetBucket']();
 assert.deepEqual(buckets,[700042,700042,27]);
 // Two simultaneous photographers must remain isolated, including when one leaves.
 context.source=42;handlers['uz_autoshot:server:setBucket'](999);
 context.source=43;handlers['uz_autoshot:server:setBucket'](999);
 context.source=42;handlers['uz_autoshot:server:resetBucket']();
 context.source=43;handlers['uz_autoshot:server:resetBucket']();
 assert.deepEqual(buckets.slice(-4),[700042,700043,27,27]);
 context.source=42;
 const baseline=new PNG({width:100,height:100});baseline.data.fill(0);
 const hair=PNG.sync.read(PNG.sync.write(baseline));
 for(const [x,y,w,h] of [[25,10,50,10],[25,20,5,65],[40,40,20,3],[45,60,10,3]]) {
  for(let yy=y;yy<y+h;yy++)for(let xx=x;xx<x+w;xx++)hair.data.set([80,60,40,255],(yy*100+xx)*4);
 }
 handlers['uz_autoshot:server:processCapture']({...payload,filename:'male/2/1',imageData:PNG.sync.write(hair).toString('base64'),hairBaseline:PNG.sync.write(baseline).toString('base64')});
 assert.deepEqual(replies.at(-1),['uz_autoshot:client:captureSaved',42,'test',true]);
 const saved=PNG.sync.read(fs.readFileSync(path.join(directory,'shots','male','2','1.png')));
 assert.equal(saved.data[(80*100+27)*4+3],255);
 assert.equal(saved.data[(41*100+45)*4+3],0);
 assert.equal(saved.data[(61*100+48)*4+3],0);
 fs.unlinkSync(path.join(directory,'shots','male','2','1.png'));
 fs.rmdirSync(path.join(directory,'shots','male','2'));
 const body=new PNG({width:32,height:32});
 for(let i=0;i<body.data.length;i+=4)body.data.set([190,140,110,255],i);
 const ink=PNG.sync.read(PNG.sync.write(body));
 for(let y=12;y<20;y++)for(let x=12;x<20;x++)ink.data.set([20,20,20,255],(y*32+x)*4);
 const tattoo={...payload,filename:'male/tattoo_ZONE_LEFT_ARM/test',tattooBaseline:PNG.sync.write(body).toString('base64'),imageData:PNG.sync.write(ink).toString('base64'),firstView:true};
 handlers['uz_autoshot:server:processCapture'](tattoo);
 const tattooPath=path.join(directory,'shots','male','tattoo_ZONE_LEFT_ARM','test.png');
 const tattooBytes=fs.readFileSync(tattooPath),tattooPng=PNG.sync.read(tattooBytes);
 assert.deepEqual([...tattooPng.data.subarray(0,4)],[190,140,110,255]);
 assert.equal(tattooPng.data[(15*32+15)*4],20);
 handlers['uz_autoshot:server:processCapture']({...tattoo,firstView:false,lastView:true,imageData:tattoo.tattooBaseline});
 assert.ok(fs.readFileSync(tattooPath).equals(tattooBytes),'An empty later angle must not replace a good tattoo');
 handlers['uz_autoshot:server:processCapture']({...tattoo,firstView:true,lastView:true,imageData:tattoo.tattooBaseline});
 assert.equal(replies.at(-1)[3],false);
 assert.match(replies.at(-1)[4],/No visible tattoo/);
 assert.ok(fs.readFileSync(tattooPath).equals(tattooBytes),'A failed retake must preserve the existing photo');
 // Simulate a difference in RGB in an entirely transparent source frame.
 const empty=PNG.sync.read(PNG.sync.write(ink));for(let i=3;i<empty.data.length;i+=4)empty.data[i]=0;
 handlers['uz_autoshot:server:processCapture']({...tattoo,firstView:true,lastView:true,imageData:PNG.sync.write(empty).toString('base64')});
 assert.equal(replies.at(-1)[3],false);assert.match(replies.at(-1)[4],/empty after processing/);
 fs.unlinkSync(tattooPath);fs.rmdirSync(path.dirname(tattooPath));
 // Delete only the exact generated test files; leave no recursive cleanup target.
 fs.unlinkSync(path.join(directory,'shots','male','11','5.png'));
 for(const target of [path.join(directory,'shots','male','11'),path.join(directory,'shots','male'),path.join(directory,'shots'),directory])fs.rmdirSync(target);
});
