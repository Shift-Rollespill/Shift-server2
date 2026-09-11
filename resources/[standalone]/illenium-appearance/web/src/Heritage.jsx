import React, {useState} from "react";
import {fathers,mothers,parentPortrait} from "./heritage.js";
import {Check} from "lucide-react";
export default function Heritage({value={},onChange,t,Slider,settings={},busy,mode="heritage"}) {
 const variation=mode==="variation", skin=mode==="skin";
 const [selected,setSelected]=useState(variation?"shapeThird":skin?"skinFirst":"shapeFirst");
 const fields=variation?["shapeThird","skinThird"]:skin?["skinFirst","skinSecond"]:["shapeFirst","shapeSecond"];
 const mix=variation?"thirdMix":skin?"skinMix":"shapeMix";
 const ids=[...fathers,...mothers].sort((a,b)=>a-b);
 const title=variation?"geneticVariation":skin?"skinResemblance":"faceResemblance";
 return <div className="heritage-controls reference-heritage">
  <h2 className="section-heading">{t(title)}</h2>
  <div className="parent-pair">{fields.map((field,i)=><button key={field} aria-label={t(variation?(i?"skin":"shape"):(i?"parentB":"parentA"))} className={"parent-card "+(selected===field?"selected":"")} disabled={busy} aria-pressed={selected===field} onClick={()=>setSelected(field)}>
   <img src={parentPortrait(value[field]??0)} alt={t(variation?(i?"skin":"shape"):(i?"parentB":"parentA"))}/>
   <strong>{t(variation?(i?"skin":"shape"):(i?"parentB":"parentA"))}</strong>
  </button>)}</div>
  <Slider percentage label={t(variation?"influence":"resemblance")} value={value[mix]} settings={settings[mix]} onChange={v=>onChange(mix,v)}/>
  <h2 className="section-heading">{t(variation?"variationHeads":skin?"parentSkin":"parentFaces")}</h2>
  <div className="parent-grid">{ids.filter(id=>id>=(settings[selected]?.min??0)&&id<=(settings[selected]?.max??45)).map(id=><button key={id} data-tile disabled={busy} aria-label={t("parent")+" "+id} aria-pressed={value[selected]===id} className={value[selected]===id?"selected":""} onClick={()=>onChange(selected,id)}>
   <img src={parentPortrait(id)} alt=""/><span>{t("parent")} {id}{value[selected]===id&&<Check/>}</span>
  </button>)}</div>
 </div>;
}
