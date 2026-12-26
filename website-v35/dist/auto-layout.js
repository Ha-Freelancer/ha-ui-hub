'use strict';
(()=>{
 const el=id=>document.getElementById(id),preview=el('alPreview');
 const defaults={direction:'auto',align:'stretch',justify:'flex-start',wrap:'wrap',size:'fill',fixed:160,gap:16,padding:16};
 const selectKeys=['direction','align','justify','wrap','size'],rangeKeys=['fixed','gap','padding'];
 const field=k=>el('al'+k[0].toUpperCase()+k.slice(1));
 let config={...defaults},device='desktop',example='card',count=0;
 try{
  const saved=JSON.parse(localStorage.getItem('ha-ui-auto-layout-v1')||'{}');
  for(const k of selectKeys)if([...field(k).options].some(o=>o.value===saved.config?.[k]))config[k]=saved.config[k];
  for(const k of rangeKeys){const n=saved.config?.[k];if(Number.isInteger(n)&&n>=+field(k).min&&n<=+field(k).max)config[k]=n;}
  if(['desktop','mobile'].includes(saved.device))device=saved.device;
  if(['card','button','image','input','signup','signin'].includes(saved.example))example=saved.example;
 }catch{}
 function dir(){return config.direction==='auto'?(device==='mobile'?'column':'row'):config.direction;}
 function css(){
  const row=config.direction==='auto'?'row':config.direction;
  const sizing=config.size==='fill'?(row.startsWith('column')?'flex: 0 1 auto;\n  width: 100%;\n  min-width: 0;':'flex: 1 1 0;\n  min-width: 0;'):config.size==='hug'?'flex: 0 1 auto;\n  width: max-content;\n  max-width: 100%;':'flex: 0 1 auto;\n  width: '+config.fixed+'px;\n  max-width: 100%;';
  let out='.ha-auto-layout {\n  display: flex;\n  flex-direction: '+row+';\n  flex-wrap: '+config.wrap+';\n  align-items: '+config.align+';\n  justify-content: '+config.justify+';\n  gap: '+config.gap+'px;\n  padding: '+config.padding+'px;\n}\n.ha-auto-layout > * {\n  '+sizing+'\n  box-sizing: border-box;\n}';
  if(config.direction==='auto')out+='\n@media (max-width: 650px) {\n  .ha-auto-layout { flex-direction: column; }\n  .ha-auto-layout > * { '+(config.size==='fill'?'flex: 0 1 auto; width: 100%;':'max-width: 100%;')+' }\n}';
  return out;
 }
 function render(){
  for(const key of [...selectKeys,...rangeKeys])field(key).value=config[key];
  for(const key of rangeKeys)el(field(key).id+'Value').textContent=config[key]+'px';
  el('alFixedControl').hidden=config.size!=='fixed';
  preview.dataset.size=config.size;preview.dataset.axis=dir().startsWith('column')?'vertical':'horizontal';preview.classList.toggle('al-mobile',device==='mobile');
  const vars={direction:dir(),align:config.align,justify:config.justify,wrap:config.wrap,gap:config.gap+'px',padding:config.padding+'px',fixed:config.fixed+'px'};
  for(const [key,v] of Object.entries(vars))preview.style.setProperty('--al-'+key,v);
  for(const b of document.querySelectorAll('[data-al-device]'))b.setAttribute('aria-pressed',String(b.dataset.alDevice===device));
  for(const b of document.querySelectorAll('[data-al-example]'))b.setAttribute('aria-pressed',String(b.dataset.alExample===example));
  for(const panel of document.querySelectorAll('[data-al-panel]'))panel.hidden=panel.dataset.alPanel!==example;
  el('alViewport').textContent=(device==='mobile'?'Mobile · iPhone 15 (390px max)':'Desktop · adaptive width')+' · '+dir();
  el('alCss').textContent=css();el('alCopyStatus').textContent='';
  try{localStorage.setItem('ha-ui-auto-layout-v1',JSON.stringify({config,device,example}));}catch{}
 }
 for(const key of [...selectKeys,...rangeKeys])field(key).addEventListener('input',()=>{config[key]=rangeKeys.includes(key)?Number(field(key).value):field(key).value;render();});
 for(const b of document.querySelectorAll('[data-al-device]'))b.addEventListener('click',()=>{device=b.dataset.alDevice;render();});
 for(const b of document.querySelectorAll('[data-al-example]'))b.addEventListener('click',()=>{example=b.dataset.alExample;render();});
 el('resetAutoLayout').addEventListener('click',()=>{config={...defaults};render();el('alCopyStatus').textContent='Default layout restored.';});
 el('copyAutoLayout').addEventListener('click',async()=>{let ok=false;const value=css();try{await navigator.clipboard.writeText(value);ok=true;}catch{const a=document.createElement('textarea');a.value=value;a.style.position='fixed';a.style.opacity='0';document.body.append(a);a.select();try{ok=document.execCommand('copy');}catch{}a.remove();}el('alCopyStatus').textContent=ok?'Auto Layout CSS copied.':'Copy unavailable. Select the CSS shown below.';});
 for(const b of document.querySelectorAll('[data-al-detail]'))b.addEventListener('click',()=>{const detail=el(b.dataset.alDetail);detail.hidden=!detail.hidden;b.setAttribute('aria-expanded',String(!detail.hidden));b.textContent=detail.hidden?'View details':'Hide details';});
 for(const b of document.querySelectorAll('[data-al-counter]'))b.addEventListener('click',()=>{count=b.dataset.alCounter==='reset'?0:Math.max(0,count+(b.dataset.alCounter==='add'?1:-1));el('alCount').textContent='Items: '+count;});
 el('alInputForm').addEventListener('submit',e=>{e.preventDefault();const input=el('alDemoInput'),ok=input.validity.valid;input.setAttribute('aria-invalid',String(!ok));el('alInputStatus').textContent=ok?'Valid email format. No data sent.':'Enter a valid email address.';if(!ok)input.focus();});
 el('alInputForm').addEventListener('reset',()=>{el('alDemoInput').removeAttribute('aria-invalid');el('alInputStatus').textContent='Input cleared.';});
 for(const id of ['alSignup','alSignin'])el(id).addEventListener('submit',e=>{
  e.preventDefault();const invalid=[...e.currentTarget.querySelectorAll('input')].find(input=>!input.validity.valid);
  const result=e.currentTarget.querySelector('[role="status"]');
  for(const input of e.currentTarget.querySelectorAll('input'))input.setAttribute('aria-invalid',String(!input.validity.valid));
  if(invalid){result.textContent='Check the required fields and use a valid email'+(id==='alSignup'?' and at least 8 password characters.':'.');invalid.focus();return;}
  result.textContent=id==='alSignup'?'Demo sign-up validated. No account created.':'Demo sign-in validated. No account accessed.';
  e.currentTarget.querySelector('input[type=password]').value='';
 });
 render();
})();
