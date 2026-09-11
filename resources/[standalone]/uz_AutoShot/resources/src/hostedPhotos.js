let cached, expires=0;
export async function hostedPhoto(name){
 if(!cached||Date.now()>expires){
  expires=Date.now()+15000;
  cached=fetch(`https://${GetParentResourceName()}/getHostedPhotoIndex`,{method:'POST',headers:{'Content-Type':'application/json'},body:'{}'}).then(r=>r.json()).catch(e=>{cached=null;throw e});
 }
 const index=await cached;
 if(!index[name])throw Error('Image is not uploaded yet');
 return index[name];
}
