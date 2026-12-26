(()=>{
'use strict';
const $=id=>document.getElementById(id);
const root=$('breakpoints');if(!root)return;
const tiers=[
 {id:'watch',name:'Watch / compact',min:0,cols:1,margin:8,gap:8,sample:200},
 {id:'xs',name:'Small phone',min:320,cols:1,margin:16,gap:12,sample:360},
 {id:'sm',name:'Large phone',min:480,cols:2,margin:16,gap:16,sample:540},
 {id:'md',name:'Tablet',min:768,cols:2,margin:24,gap:16,sample:820},
 {id:'lg',name:'Laptop',min:1024,cols:3,margin:24,gap:20,sample:1280},
 {id:'xl',name:'Desktop',min:1440,cols:4,margin:32,gap:24,sample:1440},
 {id:'xxl',name:'Wide desktop / TV',min:1920,cols:4,margin:40,gap:32,sample:2560}
];
// Representative design viewports, not certified measurements for each model.
const catalog={
 Apple:[
 ['Apple Watch compact','Watch',184,224],['Apple Watch large','Watch',208,248],['iPhone SE / compact','Phone',375,667],['iPhone mini profile','Phone',360,780],['iPhone 15','Phone',390,844],['iPhone Pro profile','Phone',393,852],['iPhone Plus / Pro Max profile','Phone',430,932],['iPad mini profile','Tablet',744,1133],['iPad / Air profile','Tablet',820,1180],['iPad Pro large profile','Tablet',1024,1366],['MacBook Air profile','Laptop',1280,832],['MacBook Pro profile','Laptop',1512,982],['iMac profile','Desktop',2560,1600],['Mac / Studio display profile','Desktop',2560,1440],['Apple TV profile','TV',1920,1080]],
 Samsung:[
 ['Galaxy Watch small','Watch',192,192],['Galaxy Watch large','Watch',224,224],['Galaxy A compact','Phone',360,800],['Galaxy S standard','Phone',360,780],['Galaxy S Plus','Phone',384,854],['Galaxy S Ultra','Phone',412,915],['Galaxy Z Flip cover profile','Foldable',360,360],['Galaxy Z Flip open','Foldable',360,880],['Galaxy Z Fold cover','Foldable',360,840],['Galaxy Z Fold open','Foldable',673,841],['Galaxy Tab compact','Tablet',600,960],['Galaxy Tab standard','Tablet',800,1280],['Galaxy Tab Ultra profile','Tablet',1200,1800],['Galaxy Book','Laptop',1366,768],['Samsung monitor / TV','TV',3840,2160]],
 Google:[
 ['Pixel Watch','Watch',200,200],['Pixel A series','Phone',393,851],['Pixel standard','Phone',412,915],['Pixel Pro / XL','Phone',430,932],['Pixel Fold cover','Foldable',393,852],['Pixel Fold open','Foldable',800,900],['Pixel Tablet','Tablet',800,1280],['Chromebook','Laptop',1366,768],['Google TV','TV',1920,1080]],
 Microsoft:[
 ['Surface Duo folded','Foldable',360,720],['Surface Duo open','Foldable',720,720],['Surface Go','Tablet',900,600],['Surface Pro','Tablet',1280,800],['Surface Laptop','Laptop',1536,1024],['Surface Studio','Desktop',1920,1280],['Windows desktop','Desktop',1920,1080],['Xbox / TV','TV',1920,1080]],
 'Other manufacturers':[
 ['Android compact (Motorola / Nokia)','Phone',320,640],['Android standard (Xiaomi / Redmi)','Phone',360,800],['Android large (OnePlus / Oppo / Vivo)','Phone',412,915],['Honor / Huawei foldable cover','Foldable',393,852],['Honor / Huawei foldable open','Foldable',768,900],['Lenovo / Amazon compact tablet','Tablet',600,960],['Lenovo / Xiaomi large tablet','Tablet',800,1280],['Dell / HP / Lenovo laptop','Laptop',1366,768],['ASUS / Acer laptop','Laptop',1440,900],['Dell / LG desktop','Desktop',1920,1080],['Ultrawide monitor','Desktop',3440,1440],['LG / Sony / TCL 4K TV','TV',3840,2160],['8K display profile','TV',7680,4320],['Generic smartwatch','Watch',200,200]]
};
const devices=Object.entries(catalog).flatMap(([brand,rows])=>rows.map((r,i)=>({id:brand+':'+i,brand,name:r[0],type:r[1],w:r[2],h:r[3]})));
const allTypes=['Watch','Phone','Foldable','Tablet','Laptop','Desktop','TV'];
const brand=$('bpBrand'),type=$('bpType'),preset=$('bpDevice'),w=$('bpWidth'),h=$('bpHeight'),frame=$('bpFrame'),stage=$('bpStage');
const option=(el,value,label)=>{const o=document.createElement('option');o.value=value;o.textContent=label;el.append(o)};
option(brand,'all','All manufacturers');Object.keys(catalog).forEach(x=>option(brand,x,x));
option(type,'all','All device types');allTypes.forEach(x=>option(type,x,x));
let active=null, label='Custom viewport', width=390,height=844;
function list(selectId){
 preset.replaceChildren();option(preset,'custom','Custom size');
 devices.filter(d=>(brand.value==='all'||d.brand===brand.value)&&(type.value==='all'||d.type===type.value)).forEach(d=>option(preset,d.id,d.name+' · '+d.w+' × '+d.h));
 if(selectId && [...preset.options].some(o=>o.value===selectId))preset.value=selectId;
}
const clamp=n=>Math.max(160,Math.min(7680,Math.round(n)));
function choose(d){if(!d)return;active=d;label=d.name;width=d.w;height=d.h;w.value=width;h.value=height;render();}
function custom(nextLabel='Custom viewport'){active=null;label=nextLabel;preset.value='custom';render();}
function scaleFrame(){
 const available=Math.max(1,stage.clientWidth-24);
 const scale=Math.min(1,available/width,390/height);
 frame.style.transform='scale('+scale+')';frame.style.width=width+'px';frame.style.height=height+'px';
 stage.style.height=Math.ceil(height*scale+24)+'px';
 $('bpScale').textContent='Scaled preview · '+Math.round(scale*100)+'% · layout calculated from the selected CSS width.';
}
function render(){
 const t=tiers.filter(t=>width>=t.min).at(-1);
 const sidebar=width>=1024;
 frame.dataset.sidebar=sidebar;frame.dataset.compact=width<480;
 frame.style.setProperty('--bp-cols',t.cols);frame.style.setProperty('--bp-gap',t.gap+'px');frame.style.setProperty('--bp-margin',t.margin+'px');
 $('bpTitle').textContent=label+' · '+width+' × '+height+' px';
 $('bpInfo').textContent=t.name+' · '+t.cols+' '+(t.cols===1?'column':'columns')+' · '+t.margin+'px margin · '+t.gap+'px gap';
 root.querySelectorAll('[data-bp-tier]').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.bpTier===t.id)));
 scaleFrame();
}
function setCustom(nextW,nextH,caption){width=clamp(nextW);height=clamp(nextH);w.value=width;h.value=height;custom(caption)}
tiers.forEach((t,i)=>{const b=document.createElement('button');b.className='quiet bp-tier';b.type='button';b.dataset.bpTier=t.id;b.setAttribute('aria-pressed','false');const title=document.createElement('strong'),range=document.createElement('span');title.textContent=t.name;range.textContent=t.min+'–'+(i===tiers.length-1?'∞':tiers[i+1].min-1)+'px';b.append(title,range);b.addEventListener('click',()=>setCustom(t.sample,t.sample<768?Math.round(t.sample*2):Math.round(t.sample*0.65),t.name+' example'));$('bpTiers').append(b)});
const refresh=()=>{list();if(preset.options.length>1){preset.selectedIndex=1;choose(devices.find(d=>d.id===preset.value))}else custom()};
brand.addEventListener('change',refresh);type.addEventListener('change',refresh);
preset.addEventListener('change',()=>{if(preset.value==='custom')custom();else choose(devices.find(d=>d.id===preset.value))});
[w,h].forEach(input=>{input.addEventListener('input',()=>{if(w.value!==''&&h.value!==''&&w.validity.valid&&h.validity.valid){width=Number(w.value);height=Number(h.value);custom()}});input.addEventListener('change',()=>setCustom(Number(w.value)||width,Number(h.value)||height,'Custom viewport'))});
$('bpRotate').addEventListener('click',()=>{[width,height]=[height,width];w.value=width;h.value=height;render()});
$('bpCurrent').addEventListener('click',()=>setCustom(window.innerWidth,window.innerHeight,'Current browser viewport'));
function reset(){brand.value='all';type.value='all';const d=devices.find(d=>d.name==='iPhone 15');list(d.id);choose(d)}
$('bpReset').addEventListener('click',reset);
const css=tiers.map((t,i)=>{const rules='  --ha-columns: '+t.cols+';\n  --ha-margin: '+t.margin+'px;\n  --ha-gap: '+t.gap+'px;';return i===0?':root {\n'+rules+'\n}':'@media (min-width: '+t.min+'px) {\n  :root {\n'+rules.replace(/^/gm,'  ')+'\n  }\n}'}).join('\n\n')+'\n\n.ha-grid {\n  display: grid;\n  grid-template-columns: repeat(var(--ha-columns), minmax(0, 1fr));\n  gap: var(--ha-gap);\n  padding-inline: var(--ha-margin);\n}';
$('bpCss').textContent=css;
async function copy(txt,description){try{await navigator.clipboard.writeText(txt);$('bpStatus').textContent=description+' copied.'}catch{const ta=document.createElement('textarea');ta.value=txt;root.append(ta);ta.select();let ok=false;try{ok=document.execCommand('copy')}catch{}ta.remove();$('bpStatus').textContent=ok?description+' copied.':'Copy unavailable. Select the CSS manually.'}}
$('bpCopyCss').addEventListener('click',()=>copy(css,'Breakpoint CSS'));
$('bpCopyJson').addEventListener('click',()=>copy(JSON.stringify(Object.fromEntries(tiers.map(t=>[t.id,{minWidth:t.min,columns:t.cols,margin:t.margin,gap:t.gap}])),null,2),'Breakpoint JSON'));
reset();if(typeof ResizeObserver==='function')new ResizeObserver(scaleFrame).observe(stage);else window.addEventListener('resize',scaleFrame);
})();
