const test=require('node:test'), assert=require('node:assert/strict');
const fs=require('fs'),os=require('os'),path=require('path'),vm=require('vm');
test('photo reservations isolate workers, survive reconnect through saved files, and reject unsafe paths',()=>{
 const root=fs.mkdtempSync(path.join(os.tmpdir(),'photo-jobs-'));
 try {
  const handlers={}, replies=[];
  const ctx={require,source:1,GetResourcePath:()=>root,GetCurrentResourceName:()=> 'uz_AutoShot',GetConvar:(k,v)=>v,IsPlayerAceAllowed:()=>true,onNet:(n,f)=>handlers[n]=f,on:(n,f)=>handlers[n]=f,emitNet:(...v)=>replies.push(v)};
  vm.createContext(ctx);
  // The production server.js already declares these names in the same runtime.
  vm.runInContext('const fs = require("fs"); const path = require("path");',ctx);
  vm.runInContext(fs.readFileSync(path.join(__dirname,'photo_jobs.js'),'utf8'),ctx);
  const claim=(name)=>{handlers['uz_autoshot:server:claimPhoto']('request',name);return replies.at(-1).at(-1)};
  assert.equal(claim('male/11/5'),'capture');
  ctx.source=2;assert.equal(claim('male/11/5'),'busy');assert.equal(claim('female/11/5'),'capture');
  ctx.source=1;handlers.playerDropped();ctx.source=2;assert.equal(claim('male/11/5'),'capture');
  fs.mkdirSync(path.join(root,'shots/male/11'),{recursive:true});
  fs.writeFileSync(path.join(root,'shots/male/11/5.png'),Buffer.alloc(64));
  assert.equal(claim('male/11/5'),'complete');
  assert.equal(claim('../outside'),'denied');
  handlers['uz_autoshot:server:releasePhotos']();ctx.source=3;assert.equal(claim('female/11/5'),'capture');
 } finally {fs.rmSync(root,{recursive:true,force:true});}
});
