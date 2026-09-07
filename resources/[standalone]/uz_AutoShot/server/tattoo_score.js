const { PNG } = require('pngjs');
function tattooScore(capture, baseline) {
 const a=PNG.sync.read(capture), b=PNG.sync.read(baseline);
 if(a.width!==b.width || a.height!==b.height)throw new Error('Tattoo baseline resolution mismatch');
 // Score only the centre square that survives the final thumbnail crop.
 const size=Math.min(a.width,a.height), x0=Math.floor((a.width-size)/2), y0=Math.floor((a.height-size)/2);
 let score=0;
 for(let y=y0;y<y0+size;y++)for(let x=x0;x<x0+size;x++){
  const i=(y*a.width+x)*4, delta=Math.max(Math.abs(a.data[i]-b.data[i]),Math.abs(a.data[i+1]-b.data[i+1]),Math.abs(a.data[i+2]-b.data[i+2]));
  if(delta>25)score+=delta;
 }
 return score;
}
module.exports={tattooScore};
