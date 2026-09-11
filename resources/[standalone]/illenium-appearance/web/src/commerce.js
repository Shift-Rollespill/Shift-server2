export function allowedItem(context,field,id,drawable) {
 const idKey=field==='props'?'prop_id':'component_id';
 if(context.baseline?.[field]?.some(item=>item[idKey]===id && item.drawable===drawable)) return true;
 const list=context.rules?.allowed?.[field]?.[id];
 return list == null || drawable < 0 || list.includes(drawable);
}
export function itemPrice(context,field,id,drawable) {
 if (!context.pricing || drawable<0) return 0;
 const p=context.pricing;
 const exact=context.rules?.items?.[field]?.[id]?.[drawable] ?? p.items?.[field]?.[id]?.[drawable];
 if(exact!=null) return Math.max(0,Math.floor(exact));
 const base=p[field]?.[id] || 0;
 return base ? base+(drawable%5)*(p.variationStep || 0) : 0;
}
export function totalPrice(context,data) {
 if(!context.pricing || !context.baseline || !data) return context.shopCost || 0;
 let total=0;
 for(const [field,idKey] of [['components','component_id'],['props','prop_id']]) {
  for(const item of data[field] || []) {
   const old=context.baseline[field]?.find(x=>x[idKey]===item[idKey]);
   if(old?.drawable!==item.drawable) total+=itemPrice(context,field,item[idKey],item.drawable);
  }
 }
 return total;
}
