'use strict';
const defaults={primary:'#7271FB',accent:'#9dacfb',surface:'#ffffff',ink:'#231e4a',font:'system',size:16,radius:20,spacing:16,blur:40,shadow:24,opacity:12};
const fonts={system:'-apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif',serif:'Georgia, "Times New Roman", serif',mono:'ui-monospace, SFMono-Regular, Menlo, monospace'};
const $=id=>document.getElementById(id);
const inputs=Object.keys(defaults);
let state={...defaults};
try{const saved=JSON.parse(localStorage.getItem('ha-ui-tokens-v1')||'{}');for(const key of inputs){const v=key==='primary'&&['#0610fc','#1318a7'].includes(typeof saved[key]==='string'?saved[key].toLowerCase():'')&&!localStorage.getItem('ha-ui-purple-buttons-v1')?defaults.primary:saved[key];if(typeof defaults[key]==='number'){const el=$(key);if(Number.isFinite(v)&&v>=Number(el.min)&&v<=Number(el.max))state[key]=v;}else if(key==='font'){if(Object.hasOwn(fonts,v))state[key]=v;}else if(typeof v==='string'&&/^#[0-9a-f]{6}$/i.test(v))state[key]=v;}}catch{}
function readable(hex){const rgb=hex.slice(1).match(/../g).map(v=>parseInt(v,16)/255).map(v=>v<=.04045?v/12.92:((v+.055)/1.055)**2.4);const l=.2126*rgb[0]+.7152*rgb[1]+.0722*rgb[2];return l>.179?'#000000':'#ffffff';}
function elevationTokens(){
 const d=state.shadow,a=state.opacity/100;
 const scale=[[.08,.33,1],[.17,.67,1.15],[.33,1,1.35],[.5,1.5,1.65]];
 return Object.fromEntries([['elevation-0','none'],...scale.map(([y,blur,alpha],i)=>['elevation-'+(i+1),'0 '+Math.round(d*y)+'px '+Math.round(d*blur)+'px rgba(10, 11, 37, '+Math.min(1,a*alpha).toFixed(2)+')'])]);
}
function syncShadowSystem(){
 const elevations=elevationTokens();
 for(const [key,value] of Object.entries(elevations))document.documentElement.style.setProperty('--'+key,value);
 $('shadowSystemDepth').value=state.shadow;$('shadowSystemDepthValue').textContent=state.shadow+'px';
 $('shadowSystemOpacity').value=state.opacity;$('shadowSystemOpacityValue').textContent=state.opacity+'%';
 for(let i=0;i<=4;i++)$('shadowCode'+i).textContent=elevations['elevation-'+i];
 $('shadowCopyStatus').textContent='';
}
function tokens(){return {'primary':state.primary,'accent':state.accent,'surface':state.surface,'ink':state.ink,'card-bg':state.surface===defaults.surface?'#1318A7':state.surface,'card-ink':state.surface===defaults.surface&&state.ink===defaults.ink?'#FFFFFF':state.ink,'on-primary':readable(state.primary),'on-accent':readable(state.accent),'font':fonts[state.font],'size':state.size+'px','radius':state.radius+'px','space':state.spacing+'px','blur':state.blur+'px','shadow':state.shadow+'px','shadow-opacity':(state.opacity/100).toFixed(2),...elevationTokens()};}
function exportText(){const t=tokens();return $('format').value==='json'?JSON.stringify(t,null,2):':root {\n'+Object.entries(t).map(([k,v])=>'  --'+k+': '+v+';').join('\n')+'\n}';}
function update(){if(!$('taskReport').hidden&&!$('loading').disabled)$('taskNote').textContent='Tokens changed. Run again to refresh your results.';for(const key of inputs){$(key).value=state[key];const out=$(key+'Value');if(out)out.textContent=typeof state[key]==='number'?state[key]+(key==='opacity'?'%':'px'):state[key].toUpperCase();}for(const [key,value] of Object.entries(tokens()))$('preview').style.setProperty('--'+key,value);syncShadowSystem();$('tokens').textContent=exportText();$('copyStatus').textContent='';try{localStorage.setItem('ha-ui-tokens-v1',JSON.stringify(state));localStorage.setItem('ha-ui-purple-buttons-v1','1');}catch{}}
inputs.forEach(key=>$(key).addEventListener('input',()=>{state[key]=typeof defaults[key]==='number'?Number($(key).value):$(key).value;update();}));
$('reset').addEventListener('click',()=>{state={...defaults};update();$('copyStatus').textContent='Default tokens restored.';});
$('format').addEventListener('change',()=>{$('tokens').textContent=exportText();$('copyStatus').textContent='';});
$('copy').addEventListener('click',async()=>{const value=exportText();try{await navigator.clipboard.writeText(value);$('copyStatus').textContent='Tokens copied to clipboard.';}catch{const area=document.createElement('textarea');area.value=value;area.style.position='fixed';area.style.opacity='0';document.body.append(area);area.select();area.setSelectionRange(0,value.length);let ok=false;try{ok=document.execCommand('copy');}catch{}area.remove();$('copyStatus').textContent=ok?'Tokens copied to clipboard.':'Copy unavailable. Select and copy the tokens shown above.';}});
function mode(mobile){$('preview').classList.toggle('mobile',mobile);$('mobile').setAttribute('aria-pressed',String(mobile));$('desktop').setAttribute('aria-pressed',String(!mobile));$('viewportLabel').textContent=mobile?'Mobile · iPhone 15 (390 px max)':'Desktop · adaptive width';}
$('mobile').onclick=()=>mode(true);$('desktop').onclick=()=>mode(false);
document.querySelectorAll('[data-filter]').forEach(btn=>btn.addEventListener('click',()=>{document.querySelectorAll('[data-filter]').forEach(b=>b.setAttribute('aria-pressed',String(b===btn)));document.querySelectorAll('[data-category]').forEach(s=>s.hidden=btn.dataset.filter!=='all'&&s.dataset.category!==btn.dataset.filter);}));
const filter=category=>document.querySelector('[data-filter="'+category+'"]').click();
const focusControl=()=>{$('primary').scrollIntoView({block:'center'});$('primary').focus({preventScroll:true});};
let savedWorkspace=null;
try{const data=JSON.parse(localStorage.getItem('ha-ui-workspace-v1')||'null');if(data&&typeof data.name==='string'&&data.tokens&&inputs.every(k=>Object.hasOwn(data.tokens,k)))savedWorkspace=data;}catch{}
function openWorkspace(){filter('cards');$('workspaceEditor').hidden=false;document.querySelector('[data-demo="Workspace opened"]').setAttribute('aria-expanded','true');$('workspaceName').focus();}
function closeWorkspace(){$('workspaceEditor').hidden=true;const btn=document.querySelector('[data-demo="Workspace opened"]');btn.setAttribute('aria-expanded','false');btn.focus();}
document.querySelector('[data-demo="Primary action"]').onclick=focusControl;
document.querySelector('[data-demo="Secondary action"]').onclick=()=>{location.hash='blog';};
document.querySelector('[data-demo="Outline action"]').onclick=()=>{filter('cards');document.querySelector('[data-category="cards"]').scrollIntoView({block:'nearest'});};
document.querySelector('[data-demo="Workspace opened"]').onclick=openWorkspace;
$('closeWorkspace').onclick=closeWorkspace;
$('saveWorkspace').onclick=()=>{const name=$('workspaceName').value.trim();if(!name){$('workspaceStatus').textContent='Enter a workspace name.';$('workspaceName').focus();return;}savedWorkspace={name,tokens:{...state}};try{localStorage.setItem('ha-ui-workspace-v1',JSON.stringify(savedWorkspace));$('workspaceStatus').textContent='Saved “'+name+'” on this device.';}catch{$('workspaceStatus').textContent='Saved for this session only (storage unavailable).';}};
const navViews={
Home:{description:'Your design system overview. Explore the component library and saved work.',label:'Explore components',action:()=>{filter('all');document.querySelector('[data-filter="all"]').focus();}},
Explore:{description:'Browse buttons, cards and navigation in your component library.',label:'Show components',action:()=>{filter('all');document.querySelector('[data-filter="all"]').focus();}},
Saved:{description:()=>savedWorkspace?'Saved workspace: '+savedWorkspace.name:'No saved design yet. Create one from the workspace card.',label:()=>savedWorkspace?'Restore saved design':'Create a saved design',action:()=>{if(!savedWorkspace){openWorkspace();return;}state={...savedWorkspace.tokens};update();$('navDescription').textContent='Restored '+savedWorkspace.name+' into your live preview.';}},
Profile:{description:'Your design settings are stored locally in this browser, without an account.',label:'Edit design settings',action:focusControl}
};
function showNav(name){const view=navViews[name];document.querySelectorAll('[data-demo-nav]').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.demoNav===name)));$('navState').textContent='Viewing '+name;$('navDescription').textContent=typeof view.description==='function'?view.description():view.description;$('navAction').textContent=typeof view.label==='function'?view.label():view.label;$('navAction').onclick=view.action;}
document.querySelectorAll('[data-demo-nav]').forEach(btn=>btn.onclick=()=>showNav(btn.dataset.demoNav));
function luminance(hex){return hex.slice(1).match(/../g).map(v=>parseInt(v,16)/255).map(v=>v<=.04045?v/12.92:((v+.055)/1.055)**2.4).reduce((sum,v,i)=>sum+v*[.2126,.7152,.0722][i],0);}
function contrast(a,b){const x=luminance(a),y=luminance(b);return (Math.max(x,y)+.05)/(Math.min(x,y)+.05);}
function auditChecks(snapshot){
 const primary=contrast(snapshot.primary,readable(snapshot.primary)),accent=contrast(snapshot.accent,readable(snapshot.accent)),text=contrast(snapshot.surface,snapshot.ink);
 const sizes=[...document.querySelectorAll('.button-row .demo, .demo-nav button')].filter(e=>!e.disabled&&e.getClientRects().length).map(e=>e.getBoundingClientRect().height);
 const min=sizes.length?Math.min(...sizes):0;
 const valid=inputs.every(k=>typeof defaults[k]==='number'?Number.isFinite(snapshot[k])&&snapshot[k]>=Number($(k).min)&&snapshot[k]<=Number($(k).max):k==='font'?Object.hasOwn(fonts,snapshot[k]):/^#[0-9a-f]{6}$/i.test(snapshot[k]));
 return [
 ['Primary button contrast',primary>=4.5,primary.toFixed(2)+':1 (target 4.5:1)'],
 ['Secondary button contrast',primary>=4.5,primary.toFixed(2)+':1 (target 4.5:1)'],
 ['Text on solid surface',text>=4.5,text.toFixed(2)+':1 (target 4.5:1)'],
 ['Visible button touch height',min>=44,min.toFixed(0)+' px (target 44 px)'],
 ['Token values',valid,valid?'All colour, font and numeric tokens are valid.':'One or more tokens are invalid.']
 ];
}
$('loading').onclick=async()=>{const b=$('loading'),snapshot={...state};b.disabled=true;b.textContent='Running checks…';$('taskReport').hidden=false;$('taskProgress').value=0;$('taskResults').replaceChildren();$('taskSummary').textContent='Checking your design…';$('taskNote').textContent='';let passed=0;try{const checks=auditChecks(snapshot);for(const [name,ok,detail] of checks){const li=document.createElement('li'),heading=document.createElement('strong');heading.textContent=(ok?'Pass — ':'Review — ')+name;li.append(heading,document.createTextNode(detail));$('taskResults').append(li);$('taskProgress').value++;if(ok)passed++;await new Promise(resolve=>setTimeout(resolve,90));}$('taskSummary').textContent=passed+' of '+checks.length+' passed';$('taskNote').textContent=JSON.stringify(snapshot)!==JSON.stringify(state)?'Tokens changed during the check. Run again for current results.':'Checks use the current token values and visible buttons. Glass backgrounds and complete accessibility require additional review.';$('demoStatus').textContent='Design check complete — '+passed+' of '+checks.length+' passed.';}catch{$('taskSummary').textContent='Check failed. Try again.';}finally{b.disabled=false;b.textContent='Run task';}};
update();showNav('Home');mode(window.matchMedia('(max-width: 650px)').matches);

// Site navigation routes to the existing playground panels; no demo behavior is replaced.
(()=>{
 const layout=document.querySelector('.site-layout'),sidebar=$('siteSidebar'),toggle=$('sidebarToggle'),close=$('sidebarClose'),backdrop=$('sidebarBackdrop');
 const header=document.querySelector('.site-header'),content=document.querySelector('.site-content'),footer=document.querySelector('footer');
 const wide=window.matchMedia('(min-width: 1200px)');
 const links=[...sidebar.querySelectorAll('[data-side]')];
 const categories={'component-buttons':'buttons','component-cards':'cards','component-navigation':'navigation','component-inputs':'inputs','component-toggles':'toggles','component-feedback':'feedback'};
 let collapsed=false,drawer=false;
 function sync(){
  const open=wide.matches?!collapsed:drawer;
  layout.classList.toggle('sidebar-collapsed',wide.matches&&collapsed);
  layout.classList.toggle('sidebar-open',!wide.matches&&drawer);
  backdrop.hidden=wide.matches||!drawer;
  document.body.classList.toggle('sidebar-lock',!wide.matches&&drawer);
  sidebar.inert=!open;
  for(const el of [header,content,footer])el.inert=!wide.matches&&drawer;
  if(!wide.matches&&drawer){sidebar.setAttribute('role','dialog');sidebar.setAttribute('aria-modal','true');}
  else{sidebar.removeAttribute('role');sidebar.removeAttribute('aria-modal');}
  toggle.setAttribute('aria-expanded',String(open));
  $('sidebarToggleText').textContent=wide.matches?(open?'Hide sidebar':'Show sidebar'):'Menu';
 }
 function setOpen(open,restoreFocus=false){
  if(wide.matches)collapsed=!open;else drawer=open;
  sync();
  if(open&&!wide.matches)close.focus();
  if(!open&&restoreFocus)toggle.focus();
 }
 function select(id,reveal){
  const route=links.find(a=>a.dataset.side===id);
  for(const a of links){if(a===route)a.setAttribute('aria-current','location');else a.removeAttribute('aria-current');}
  if(reveal&&categories[id])filter(categories[id]);
 }
 function routeFromHash(){const id=location.hash.slice(1)||'home';if(id==='library')filter('all');select(id,true);}
 toggle.addEventListener('click',()=>setOpen(wide.matches?collapsed:!drawer,true));
 close.addEventListener('click',()=>setOpen(false,true));
 backdrop.addEventListener('click',()=>setOpen(false,true));
 sidebar.addEventListener('keydown',event=>{
  if(event.key==='Escape'){event.preventDefault();setOpen(false,true);}
  if(event.key==='Tab'&&!wide.matches&&drawer){
   const items=[close,...links],first=items[0],last=items.at(-1);
   if(event.shiftKey&&document.activeElement===first){event.preventDefault();last.focus();}
   else if(!event.shiftKey&&document.activeElement===last){event.preventDefault();first.focus();}
  }
 });
 for(const link of links)link.addEventListener('click',event=>{
  if(event.metaKey||event.ctrlKey||event.shiftKey||event.altKey)return;
  event.preventDefault();
  const id=link.dataset.side;
  if(!wide.matches)setOpen(false);
  if(id==='library')filter('all');
  select(id,true);
  if(location.hash!=='#'+id)history.pushState(null,'','#'+id);
  const target=$(id);
  if(target){target.scrollIntoView({block:'start'});if(!wide.matches){target.setAttribute('tabindex','-1');target.focus({preventScroll:true});}}
 });
 window.addEventListener('hashchange',routeFromHash);
 window.addEventListener('popstate',routeFromHash);
 wide.addEventListener('change',()=>{const wasDrawer=drawer;drawer=false;sync();if(wasDrawer)toggle.focus();});
 sync();routeFromHash();
 if(categories[location.hash.slice(1)])requestAnimationFrame(()=>$(location.hash.slice(1))?.scrollIntoView({block:'start'}));
})();

// Copy brand documentation without modifying the editable playground tokens.
(()=>{
 const status=$('brandCopyStatus');
 const brandCSS=':root {\n  --brand-background: #6523FC;\n  --webpage-bg: #4950A7;\n  --button-bg: #7271FB;\n  --bg: #1318A7;\n}';
 async function copyBrand(value){
  try{await navigator.clipboard.writeText(value);return true;}
  catch{
   const field=document.createElement('textarea');field.value=value;field.style.position='fixed';field.style.opacity='0';
   const focus=document.activeElement;document.body.append(field);field.select();field.setSelectionRange(0,value.length);
   let copied=false;try{copied=document.execCommand('copy');}catch{}field.remove();focus?.focus({preventScroll:true});return copied;
  }
 }
 for(const btn of document.querySelectorAll('[data-colour]'))btn.addEventListener('click',async()=>{
  const hex=btn.dataset.colour;
  if(await copyBrand(hex)){status.textContent=hex+' copied to clipboard.';}
  else{status.textContent='Could not copy automatically. Select and copy '+hex+'.';}
 });
 $('copyBrandPalette').addEventListener('click',async()=>{
  status.textContent=await copyBrand(brandCSS)?'All four brand CSS tokens copied to clipboard.':'Could not copy automatically. Copy the HEX values from the swatches.';
 });
})();

// Additional interactive component demos. All operations are local.
(()=>{
 const variantStatus=$('variantStatus'),buttons=[...document.querySelectorAll('[data-component-action]')];
 let favourite=false,confirmed=false;
 try{favourite=localStorage.getItem('ha-ui-favourite')==='true';}catch{}
 function syncFavourite(){
  for(const button of buttons.filter(b=>b.dataset.componentAction==='favorite')){
   button.setAttribute('aria-pressed',String(favourite));
   if(button.classList.contains('icon-only')){button.setAttribute('aria-label',favourite?'Remove from favourites':'Add to favourites');button.querySelector('span').textContent=favourite?'♥':'♡';}
   else button.textContent=favourite?'Favourited':'Favourite';
  }
 }
 syncFavourite();
 for(const button of buttons)button.addEventListener('click',async()=>{
  switch(button.dataset.componentAction){
   case 'copy': $('copy').click();variantStatus.textContent='Check the export panel for clipboard status.';break;
   case 'workspace':openWorkspace();$('workspaceEditor').scrollIntoView({block:'nearest'});break;
   case 'blog':location.hash='blog';break;
   case 'reset':$('reset').click();variantStatus.textContent='Default tokens restored.';break;
   case 'confirm':confirmed=!confirmed;button.setAttribute('aria-pressed',String(confirmed));button.textContent=confirmed?'Confirmed':'Confirm';variantStatus.textContent=confirmed?'Example action confirmed.':'Confirmation cleared.';break;
   case 'favorite':favourite=!favourite;try{localStorage.setItem('ha-ui-favourite',String(favourite));}catch{}syncFavourite();variantStatus.textContent=favourite?'Added to favourites.':'Removed from favourites.';break;
   case 'download':{const css=':root {\n'+Object.entries(tokens()).map(([k,v])=>'  --'+k+': '+v+';').join('\n')+'\n}';const url=URL.createObjectURL(new Blob([css],{type:'text/css'}));const a=document.createElement('a');a.href=url;a.download='ha-ui-tokens.css';document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),1000);variantStatus.textContent='CSS download requested.';break;}
   case 'nav':filter('navigation');$('component-navigation').scrollIntoView({block:'start'});break;
  }
 });
 const email=$('demoEmail'),msg=$('demoEmailMessage');
 function validate(){const valid=email.validity.valid;email.setAttribute('aria-invalid',String(!valid));msg.textContent=valid?'Email is valid. Example form ready.':'Enter a valid email address.';return valid;}
 $('componentForm').addEventListener('submit',event=>{event.preventDefault();if(!validate())email.focus();});
 email.addEventListener('input',()=>{if(email.hasAttribute('aria-invalid'))validate();});
 function prefs(){const layout=document.querySelector('[name="demoLayout"]:checked').value;const intensity=$('demoRange').value;$('demoRangeValue').textContent=intensity+'%';$('preferencesStatus').textContent='Notifications '+($('demoSwitch').checked?'on':'off')+' · '+layout+' · '+intensity+'%';}
 for(const control of document.querySelectorAll('#demoSwitch,#demoRange,[name="demoLayout"]'))control.addEventListener('input',prefs);
 const cards=[...document.querySelectorAll('[data-feedback]')],feedbackStatus=$('feedbackStatus');
 const originals=new Map(cards.map(card=>[card,{title:card.querySelector('h5').textContent,message:card.querySelector('p').textContent,icon:card.querySelector('.feedback-icon')?.textContent}]));
 for(const card of cards)for(const btn of card.querySelectorAll('[data-feedback-action]'))btn.addEventListener('click',()=>{
  const action=btn.dataset.feedbackAction;
  if(action==='dismiss'){card.hidden=true;feedbackStatus.textContent='Message dismissed. Use Show error states to restore examples.';}
  else if(action==='review'){focusControl();}
  else if(action==='validate'){location.hash='component-inputs';filter('inputs');$('demoEmail').scrollIntoView({block:'center'});$('demoEmail').focus({preventScroll:true});}
  else if(action==='library'){location.hash='library';filter('all');$('library').scrollIntoView({block:'start'});}
  else{card.classList.add('recovered');card.querySelector('h5').textContent='Recovered successfully';card.querySelector('p').textContent=card.dataset.recovery||'The simulated retry completed. No external request was made.';const icon=card.querySelector('.feedback-icon');if(icon)icon.textContent='✓';btn.disabled=true;feedbackStatus.textContent='Example retry successful.';}
 });
 $('restoreErrors').addEventListener('click',()=>{for(const card of cards){const initial=originals.get(card);card.hidden=false;card.classList.remove('recovered');card.querySelector('h5').textContent=initial.title;card.querySelector('p').textContent=initial.message;const icon=card.querySelector('.feedback-icon');if(icon)icon.textContent=initial.icon;const retry=card.querySelector('[data-feedback-action="retry"]');if(retry)retry.disabled=false;}feedbackStatus.textContent='All example states restored.';});
})();


// Standalone toggle examples are local and independent of real device settings.
for(const button of document.querySelectorAll('[data-glass-toggle]')){
 const attr=button.getAttribute('role')==='switch'?'aria-checked':'aria-pressed';
 button.addEventListener('click',()=>{
  const on=button.getAttribute(attr)!=='true';
  button.setAttribute(attr,String(on));
  button.closest('.toggle-row').querySelector('.toggle-state').textContent=on?'On':'Off';
  const heart=button.querySelector('.toggle-heart');
  if(heart)heart.textContent=on?'♥':'♡';
 });
}


// Shadow system: share the existing live tokens, and export reusable CSS.
$('shadowSystemDepth').addEventListener('input',event=>{state.shadow=Number(event.target.value);update();});
$('shadowSystemOpacity').addEventListener('input',event=>{state.opacity=Number(event.target.value);update();});
$('resetShadows').addEventListener('click',()=>{state.shadow=defaults.shadow;state.opacity=defaults.opacity;update();$('shadowCopyStatus').textContent='Default shadows restored.';});
async function copyShadow(text){
 let ok=false;
 try{await navigator.clipboard.writeText(text);ok=true;}
 catch{const area=document.createElement('textarea');area.value=text;area.style.position='fixed';area.style.opacity='0';document.body.append(area);area.select();try{ok=document.execCommand('copy');}catch{}area.remove();}
 $('shadowCopyStatus').textContent=ok?'Shadow CSS copied to clipboard.':'Copy unavailable. Select the CSS value shown in the sample.';
}
$('copyShadowTokens').addEventListener('click',()=>copyShadow(':root {\n'+Object.entries(elevationTokens()).map(([k,v])=>'  --'+k+': '+v+';').join('\n')+'\n}'));
for(const button of document.querySelectorAll('[data-shadow-level]'))button.addEventListener('click',()=>copyShadow('box-shadow: '+elevationTokens()['elevation-'+button.dataset.shadowLevel]+';'));
