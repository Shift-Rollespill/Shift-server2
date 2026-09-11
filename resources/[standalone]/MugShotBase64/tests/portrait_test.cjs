const assert = require('node:assert/strict');
const vm = require('node:vm');
const fs = require('node:fs');
const path = require('node:path');
const code=fs.readFileSync(path.join(__dirname,'../html/js/script.js'),'utf8');
let count=0;
async function scenario({transparent=true, pixels=[0,0,0,0,80,90,100,255], fail=false, width=256, height=256}={}) {
  const calls=[];
  const canvas={width:0,height:0,getContext:()=>({drawImage:()=>{},getImageData:()=>({data:pixels})}),toDataURL:format=>{assert.equal(format,'image/png');return 'data:image/png;base64,test';}};
  class Image { constructor(){this.naturalWidth=width;this.naturalHeight=height} set src(value){queueMicrotask(()=>fail?this.onerror():this.onload())} }
  const ctx=vm.createContext({ShiftPortrait:{clean:canvas=>canvas},Image,document:{createElement:()=>canvas},window:{addEventListener:()=>{}},console:{warn:()=>{}},setTimeout,clearTimeout,GetParentResourceName:()=> 'MugShotBase64',fetch:async(_,request)=>{calls.push(JSON.parse(request.body))}});
  vm.runInContext(code,ctx);
  await ctx.convert({pMugShotTxd:'pedmugshot_01',transparent,id:4});
  assert.equal(calls.length,1,'exactly one response even on failure');count++;
  return {answer:calls[0].Answer,canvas};
}
(async()=>{
  const valid=await scenario();assert.ok(valid.answer);count++;
  assert.equal(valid.canvas.width,256);assert.equal(valid.canvas.height,256);count+=2;
  assert.equal((await scenario({pixels:[1,2,3,255]})).answer,null,'opaque capture cannot replace transparent portrait');count++;
  assert.equal((await scenario({pixels:[0,0,0,0]})).answer,null,'invisible portrait rejected');count++;
  assert.equal((await scenario({fail:true})).answer,null,'image load error resolves');count++;
  assert.equal((await scenario({width:0,height:0})).answer,null,'empty image rejected');count++;
  assert.ok((await scenario({transparent:false,pixels:[1,2,3,255]})).answer,'ordinary callers retain support');count++;
  console.log(`PASS: ${count} assertions (portrait alpha, native resolution and failure responses)`);
})().catch(error=>{console.error(error);process.exit(1)});
