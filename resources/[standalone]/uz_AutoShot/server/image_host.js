(() => {
 const path=require('path'),fs=require('fs');
 const root=GetResourcePath(GetCurrentResourceName());
 const host=require(path.join(root,'server/fivemanage.cjs'));
 let running=false;
 const pending=new Set();
 async function drain(){
  if(running)return;running=true;
  try{while(pending.size){
   const name=pending.values().next().value;
   try{await host.upload(name);pending.delete(name)}catch(e){
    console.log('[uz_AutoShot] FiveManage upload pending: '+name+' ('+e.message+')');
    break;
   }
  }}finally{running=false}
 }
 on('uz_autoshot:server:hostImage',name=>{pending.add(name);drain()});
 setInterval(()=>drain(),60000);
 // Recover uploads interrupted by a restart, without downloading or retaking photos.
 function scan(dir){if(!fs.existsSync(dir))return;for(const entry of fs.readdirSync(dir,{withFileTypes:true})){
  const file=path.join(dir,entry.name);
  if(entry.isDirectory())scan(file);
  else if(/\.(png|webp|jpg)$/.test(entry.name))pending.add(path.relative(path.join(root,'shots'),file).replaceAll('\\','/'));
 }}
 scan(path.join(root,'shots'));drain();
})();
