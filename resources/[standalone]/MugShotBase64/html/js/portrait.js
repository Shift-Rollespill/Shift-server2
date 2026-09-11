// Remove a repeated flat edge matte, including tinted and partly transparent mattes.
// Match all RGB channels and flood only from the outside; never globally erase a color.
(function (root) {
  function clean(canvas) {
    const ctx = canvas.getContext('2d', {willReadFrequently:true});
    const w=canvas.width, h=canvas.height;
    const image=ctx.getImageData(0,0,w,h), p=image.data;
    const buckets=new Map();
    const edge=[];
    for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
      if(x!==0 && y!==0 && x!==w-1 && y!==h-1) continue;
      const n=y*w+x,i=n*4; edge.push(n);
      if(p[i+3]<16) continue;
      const key=[p[i],p[i+1],p[i+2]].map(v=>Math.round(v/8)*8).join(',');
      const bucket=buckets.get(key)||{count:0,left:0,right:0};
      bucket.count++; if(x===0)bucket.left++; if(x===w-1)bucket.right++;
      buckets.set(key,bucket);
    }
    const dominant=[...buckets].filter(([,b])=>b.left>=h*.1 && b.right>=h*.1).sort((a,b)=>b[1].count-a[1].count)[0];
    if(dominant && dominant[1].count>=Math.max(8,edge.length*.12)) {
      const matte=dominant[0].split(',').map(Number), seen=new Uint8Array(w*h), queue=[];
      const visit=n=> {
        if(seen[n]) return; seen[n]=1;
        const i=n*4;
        const matches=Math.abs(p[i]-matte[0])<=8 && Math.abs(p[i+1]-matte[1])<=8 && Math.abs(p[i+2]-matte[2])<=8;
        if(p[i+3]<10 || matches) queue.push(n);
      };
      edge.forEach(visit);
      for(let k=0;k<queue.length;k++) {
        const n=queue[k],x=n%w,y=Math.floor(n/w); p[n*4+3]=0;
        if(x)visit(n-1);if(x<w-1)visit(n+1);if(y)visit(n-w);if(y<h-1)visit(n+w);
      }
    }
    let left=w,top=h,right=-1,bottom=-1;
    for(let y=0;y<h;y++)for(let x=0;x<w;x++)if(p[(y*w+x)*4+3]>16){left=Math.min(left,x);top=Math.min(top,y);right=Math.max(right,x);bottom=Math.max(bottom,y);}
    if(right<left) throw new Error('Empty portrait');
    ctx.putImageData(image,0,0);
    const result=document.createElement('canvas');
    result.width=right-left+1;result.height=bottom-top+1;
    result.getContext('2d').drawImage(canvas,left,top,result.width,result.height,0,0,result.width,result.height);
    return result;
  }
  const cache=new Map();
  function normalize(src) {
    if(cache.has(src))return cache.get(src);
    const job=new Promise((resolve,reject)=>{
      const img=new Image();img.crossOrigin='anonymous';
      const timer=setTimeout(()=>reject(new Error('Portrait timeout')),7000);
      img.onerror=()=>{clearTimeout(timer);reject(new Error('Portrait unavailable'));};
      img.onload=()=>{clearTimeout(timer);try{
        const c=document.createElement('canvas');c.width=img.naturalWidth;c.height=img.naturalHeight;
        c.getContext('2d').drawImage(img,0,0);resolve(clean(c).toDataURL('image/png'));
      }catch(e){reject(e);}};img.src=src;
    });
    cache.set(src,job);if(cache.size>40)cache.delete(cache.keys().next().value);
    job.catch(()=>cache.delete(src));return job;
  }
  function observe() {
    const update=img=>{
      const src=img.getAttribute('src');if(!src || img.dataset.cleaned===src)return;
      img.dataset.cleaned=src;
      normalize(img.src).then(url=>{if(img.getAttribute('src')!==src)return;img.dataset.cleaned=url;img.src=url;}).catch(()=>{});
    };
    new MutationObserver(records=>records.forEach(r=>{
      if(r.type==='attributes' && r.target.matches('.portrait,#card-photo,#cert-photo,.ac-cert__photo img'))update(r.target);
      r.addedNodes.forEach(n=>{if(n.nodeType!==1)return;if(n.matches('.portrait,#card-photo,#cert-photo,.ac-cert__photo img'))update(n);n.querySelectorAll('.portrait,#card-photo,#cert-photo,.ac-cert__photo img').forEach(update);});
    })).observe(document.body,{subtree:true,childList:true,attributes:true,attributeFilter:['src']});
    document.querySelectorAll('.portrait,#card-photo,#cert-photo,.ac-cert__photo img').forEach(update);
  }
  root.ShiftPortrait={clean,normalize,observe};
})(globalThis);
