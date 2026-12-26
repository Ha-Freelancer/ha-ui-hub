'use strict';
(()=>{
 const el=id=>document.getElementById(id);
 const presets={
  desktop:{label:'Desktop',width:1440,columns:12,gutter:24,margin:32},
  imac:{label:'iMac',width:2560,columns:12,gutter:32,margin:40},
  iphone:{label:'iPhone 15',width:390,columns:4,gutter:16,margin:16},
  android:{label:'Android',width:360,columns:4,gutter:16,margin:16}
 };
 let selected='desktop', drafts=Object.fromEntries(Object.entries(presets).map(([k,v])=>[k,{...v}]));
 function normalize(c){
  const mobile=c.width<600;
  c.columns=Math.max(1,Math.min(mobile?8:16,c.columns));
  c.margin=Math.max(0,Math.min(mobile?64:96,Math.floor((c.width-c.columns*12)/2),c.margin));
  c.gutter=Math.max(0,Math.min(48,c.columns>1?Math.floor((c.width-2*c.margin-c.columns*12)/(c.columns-1)):48,c.gutter));
  return c;
 }
 try{
  const saved=JSON.parse(localStorage.getItem('ha-ui-grid-v1')||'null');
  if(saved&&Object.hasOwn(presets,saved.selected))selected=saved.selected;
  for(const key of Object.keys(presets)){
   const v=saved?.drafts?.[key];
   if(v&&['columns','gutter','margin'].every(k=>Number.isInteger(v[k])))drafts[key]=normalize({...presets[key],columns:v.columns,gutter:v.gutter,margin:v.margin});
  }
 }catch{}
 const frame=el('gridFrame');
 function variables(c){return '  --grid-columns: '+c.columns+';\n  --grid-gutter: '+c.gutter+'px;\n  --grid-margin: '+c.margin+'px;';}
 const layout='\n.ha-grid {\n  box-sizing: border-box;\n  display: grid;\n  grid-template-columns: repeat(var(--grid-columns), minmax(0, 1fr));\n  gap: var(--grid-gutter);\n  padding-inline: var(--grid-margin);\n}';
 function currentCss(){return ':root {\n'+variables(drafts[selected])+'\n}\n'+layout;}
 function responsiveCss(){return ':root {\n'+variables(drafts.android)+'\n}\n@media (min-width: 390px) {\n  :root {\n'+variables(drafts.iphone)+'\n  }\n}\n@media (min-width: 768px) {\n  :root {\n'+variables(drafts.desktop)+'\n  }\n}\n@media (min-width: 1920px) {\n  :root {\n'+variables(drafts.imac)+'\n  }\n}\n'+layout;}
 function render(){
  const c=normalize(drafts[selected]),mobile=c.width<600,content=c.width-2*c.margin;
  const col=(content-(c.columns-1)*c.gutter)/c.columns;
  const main=mobile||c.columns===1?c.columns:Math.max(1,Math.round(c.columns*2/3)),aside=mobile||c.columns===1?c.columns:c.columns-main;
  el('gridColumns').max=mobile?8:16;el('gridMargin').max=mobile?64:96;
  el('gridGutter').max=Math.min(48,c.columns>1?Math.floor((content-c.columns*12)/(c.columns-1)):48);
  for(const [id,value,suffix] of [['gridColumns',c.columns,''],['gridGutter',c.gutter,'px'],['gridMargin',c.margin,'px']]){el(id).value=value;el(id+'Value').textContent=value+suffix;}
  for(const b of document.querySelectorAll('[data-grid-device]'))b.setAttribute('aria-pressed',String(b.dataset.gridDevice===selected));
  frame.style.setProperty('--frame-width',c.width+'px');frame.style.setProperty('--grid-n',c.columns);
  frame.style.setProperty('--grid-margin-pct',(c.margin/c.width*100)+'%');
  frame.style.setProperty('--grid-gap-pct',(c.gutter/content*100)+'%');
  frame.style.setProperty('--grid-main-span',main);frame.style.setProperty('--grid-aside-span',aside);
  frame.classList.toggle('grid-mobile',mobile);
  el('gridLines').replaceChildren(...Array.from({length:c.columns},()=>document.createElement('span')));
  el('gridDeviceLabel').textContent=c.label+' · '+c.width+'px';
  el('gridMeasurements').textContent=c.columns+' columns · '+c.gutter+'px gutter · '+c.margin+'px margin · '+Number(col.toFixed(1))+'px column width';
  el('gridMainBlock').textContent='Main content · '+main+' cols';
  el('gridAsideBlock').textContent='Secondary · '+aside+' cols';
  el('gridCss').textContent=currentCss();el('gridCopyStatus').textContent='';
  try{localStorage.setItem('ha-ui-grid-v1',JSON.stringify({selected,drafts}));}catch{}
 }
 for(const btn of document.querySelectorAll('[data-grid-device]'))btn.addEventListener('click',()=>{selected=btn.dataset.gridDevice;render();});
 for(const [id,key] of [['gridColumns','columns'],['gridGutter','gutter'],['gridMargin','margin']])el(id).addEventListener('input',()=>{drafts[selected][key]=Number(el(id).value);render();});
 el('resetGrid').addEventListener('click',()=>{drafts[selected]={...presets[selected]};render();el('gridCopyStatus').textContent='Default grid restored.';});
 async function copy(text){
  let ok=false;
  try{await navigator.clipboard.writeText(text);ok=true;}catch{const a=document.createElement('textarea');a.value=text;a.style.position='fixed';a.style.opacity='0';document.body.append(a);a.select();try{ok=document.execCommand('copy');}catch{}a.remove();}
  el('gridCopyStatus').textContent=ok?'Grid CSS copied to clipboard.':'Copy unavailable. Select and copy the CSS below.';
 }
 el('copyGridCss').addEventListener('click',()=>copy(currentCss()));
 el('copyGridResponsive').addEventListener('click',()=>copy(responsiveCss()));
 render();
})();
