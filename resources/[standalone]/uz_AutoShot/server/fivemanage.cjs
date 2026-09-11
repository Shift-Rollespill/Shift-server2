const fs=require('fs'),path=require('path'),https=require('https'),crypto=require('crypto');
const root=path.resolve(__dirname,'..');
const indexPath=path.join(root,'image-index.json');
const statePath=path.join(__dirname,'image-upload-state.json');
const read=p=>{try{return JSON.parse(fs.readFileSync(p,'utf8'))}catch{return {}}};
const index=read(indexPath),state=read(statePath);
function persist(){for(const [p,data] of [[indexPath,index],[statePath,state]]){
 fs.writeFileSync(p+'.pending',JSON.stringify(data));
 for(let attempt=0;;attempt++){
  try{fs.renameSync(p+'.pending',p);break}catch(e){
   if(!['EPERM','EBUSY','EACCES'].includes(e.code)||attempt>=10)throw e;
   Atomics.wait(new Int32Array(new SharedArrayBuffer(4)),0,0,50);
  }
 }
}}
function post(data,token){return new Promise((resolve,reject)=>{
 const boundary='----appearance'+crypto.randomBytes(16).toString('hex');
 const body=Buffer.concat([Buffer.from('--'+boundary+'\r\nContent-Disposition: form-data; name="file"; filename="'+data.filename+'"\r\nContent-Type: image/'+data.mime+'\r\n\r\n'),data.bytes,Buffer.from('\r\n--'+boundary+'\r\nContent-Disposition: form-data; name="path"\r\n\r\n'+data.folder+'\r\n--'+boundary+'--\r\n')]);
 const req=https.request('https://api.fivemanage.com/api/v3/file',{method:'POST',headers:{Authorization:token,'Content-Type':'multipart/form-data; boundary='+boundary,'Content-Length':Buffer.byteLength(body)}},res=>{
  let text='';res.on('data',d=>text+=d);res.on('end',()=>{
   if(res.statusCode<200||res.statusCode>=300){const e=new Error('FiveManage HTTP '+res.statusCode);e.status=res.statusCode;e.retry=Number(res.headers['retry-after'])||60;return reject(e)}
   try{const value=JSON.parse(text),url=value.data?.url||value.url;if(!url||!url.startsWith('https://'))throw Error('FiveManage response missing HTTPS URL');resolve(url)}catch(e){reject(e)}
  });
 });req.setTimeout(90000,()=>req.destroy(new Error('FiveManage timeout')));req.on('error',reject);req.end(body);
})}
async function upload(name){
 if(!/^(male|female|vehicles|objects)\/[A-Za-z0-9_./-]+\.(png|webp|jpg)$/.test(name)||name.includes('..'))throw Error('Invalid image path');
 const data=fs.readFileSync(path.join(root,'shots',name)),hash=crypto.createHash('sha256').update(data).digest('hex');
 if(state[name]===hash&&index[name]){return index[name]}
 const token=fs.readFileSync(path.join(__dirname,'fivemanage.key'),'utf8').trim();
 const mime=name.endsWith('.jpg')?'jpeg':path.extname(name).slice(1);
 const url=await post({bytes:data,mime,filename:path.basename(name),folder:'appearance/'+path.dirname(name).replaceAll('\\','/')},token);
 index[name]=url;state[name]=hash;persist();return url;
}
module.exports={upload,index};
if(require.main===module){
 (async()=>{
  const files=[];function walk(dir){for(const d of fs.readdirSync(dir,{withFileTypes:true})){const p=path.join(dir,d.name);if(d.isDirectory())walk(p);else if(/\.(png|webp|jpg)$/.test(d.name))files.push(path.relative(path.join(root,'shots'),p).replaceAll('\\','/'))}}
  walk(path.join(root,'shots'));let done=0;
  let cursor=0; async function worker(){while(cursor<files.length){const name=files[cursor++];
   for(let attempt=0;;attempt++){try{await upload(name);break}catch(e){if(e.status===429&&attempt<3){console.log('Rate limit; waiting '+e.retry+' seconds');await new Promise(r=>setTimeout(r,e.retry*1000));continue}throw e}}
   done++;if(done%25===0)console.log(done+'/'+files.length+' indexed');
   if(process.argv.includes('--one'))break;
   await new Promise(r=>setTimeout(r,250));
  }}
  await Promise.all(Array.from({length:process.argv.includes('--one')?1:4},()=>worker()));console.log('Indexed images: '+Object.keys(index).length);
 })().catch(e=>{console.error(e.message);process.exitCode=1});
}
