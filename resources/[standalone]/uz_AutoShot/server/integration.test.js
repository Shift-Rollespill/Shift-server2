const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs'),os=require('node:os'),path=require('node:path'),vm=require('node:vm');
const {PNG}=require('pngjs');
test('capture server enforces ACE, saves acknowledged images and restores the original bucket',()=>{
 const directory=fs.mkdtempSync(path.join(os.tmpdir(),'appearance-capture-test-'));
 const handlers={},replies=[],buckets=[];let allowed=false;
 const context={source:42,Buffer,console:{log(){}},GetCurrentResourceName:()=> 'uz_AutoShot',GetResourcePath:()=>directory,GetConvar:(_key,fallback)=>fallback==='false'?'true':fallback,IsPlayerAceAllowed:()=>allowed,onNet:(name,fn)=>handlers[name]=fn,on:(name,fn)=>handlers[name]=fn,emitNet:(...args)=>replies.push(args),GetPlayerRoutingBucket:()=>27,SetPlayerRoutingBucket:(source,bucket)=>buckets.push(bucket),require:id=>['skin_matte.js','tattoo_score.js'].includes(path.basename(id))?require(path.join(__dirname,path.basename(id))):require(id)};
 vm.runInNewContext(fs.readFileSync(path.join(__dirname,'server.js'),'utf8'),context);
 const png=new PNG({width:4,height:4});png.data.fill(255);
 const payload={filename:'male/11/5',imageData:'data:image/png;base64,'+PNG.sync.write(png).toString('base64'),format:'png',requestId:'test'};
 handlers['uz_autoshot:server:processCapture'](payload);
 assert.equal(fs.existsSync(path.join(directory,'shots','male','11','5.png')),false);
 allowed=true;handlers['uz_autoshot:server:processCapture'](payload);
 assert.equal(fs.existsSync(path.join(directory,'shots','male','11','5.png')),true);
 assert.deepEqual(replies.at(-1),['uz_autoshot:client:captureSaved',42,'test',true]);
 handlers['uz_autoshot:server:processCapture']({...payload,filename:'../outside'});
 assert.equal(fs.existsSync(path.join(directory,'outside.png')),false);
 handlers['uz_autoshot:server:setBucket'](999);handlers['uz_autoshot:server:setBucket'](999);handlers['uz_autoshot:server:resetBucket']();
 assert.deepEqual(buckets,[999,999,27]);
 // Delete only the exact generated test files; leave no recursive cleanup target.
 fs.unlinkSync(path.join(directory,'shots','male','11','5.png'));
 for(const target of [path.join(directory,'shots','male','11'),path.join(directory,'shots','male'),path.join(directory,'shots'),directory])fs.rmdirSync(target);
});
