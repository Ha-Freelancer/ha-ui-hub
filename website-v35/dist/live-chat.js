(()=>{
 'use strict';
 const $=id=>document.getElementById(id);
 const chat=$('live-chat');if(!chat)return;
 const log=$('haChatMessages'),form=$('haChatForm'),input=$('haChatInput'),send=$('haChatSend'),typing=$('haChatTyping'),count=$('haChatCount');
 const timers=new Set(), pending=[], urls=new Set();
 const menu=$('haChatAttachMenu'), plus=$('haChatPlus'),camera=$('haChatCamera'),tray=$('haChatPending'),attachStatus=$('haChatAttachStatus');
 let opener=null;
 function closeMenu(restore=false){menu.hidden=true;plus.setAttribute('aria-expanded','false');camera.setAttribute('aria-expanded','false');if(restore&&opener)opener.focus();}
 function toggleMenu(button){const wasOpen=!menu.hidden&&opener===button;if(wasOpen){closeMenu();return}opener=button;menu.hidden=false;plus.setAttribute('aria-expanded',String(button===plus));camera.setAttribute('aria-expanded',String(button===camera));}
 plus.addEventListener('click',()=>toggleMenu(plus));camera.addEventListener('click',()=>toggleMenu(camera));
 chat.addEventListener('keydown',e=>{if(e.key==='Escape'&&!menu.hidden){e.preventDefault();closeMenu(true)}});
 document.addEventListener('click',e=>{if(!menu.hidden&&!menu.contains(e.target)&&!plus.contains(e.target)&&!camera.contains(e.target))closeMenu()});
 menu.querySelectorAll('[data-chat-picker]').forEach(button=>button.addEventListener('click',()=>{closeMenu();$(button.dataset.chatPicker).click()}));
 function sizeLabel(bytes){return bytes<1024?bytes+' B':bytes<1048576?Math.ceil(bytes/1024)+' KB':(bytes/1048576).toFixed(1)+' MB'}
 function revoke(att){URL.revokeObjectURL(att.url);urls.delete(att.url)}
 function attachmentNode(att,removable){
  const item=document.createElement('div');item.className='ha-chat-attachment';
  if(att.preview){const img=document.createElement('img');img.src=att.url;img.alt='Attachment preview';img.loading='lazy';item.append(img)}
  const details=document.createElement('div');details.className='ha-chat-file-details';
  const title=document.createElement(removable?'span':'a');title.textContent=att.name;
  if(!removable){title.href=att.url;title.download=att.name;title.setAttribute('aria-label','Download '+att.name)}
  const size=document.createElement('small');size.textContent=sizeLabel(att.size);details.append(title,size);item.append(details);
  if(removable){const b=document.createElement('button');b.type='button';b.className='quiet ha-chat-remove';b.textContent='×';b.setAttribute('aria-label','Remove '+att.name);b.addEventListener('click',()=>{const i=pending.indexOf(att);if(i>=0){pending.splice(i,1);revoke(att);renderPending();update();attachStatus.textContent='Attachment removed.'}});item.append(b)}
  return item;
 }
 function renderPending(){tray.replaceChildren(...pending.map(a=>attachmentNode(a,true)));tray.hidden=pending.length===0}
 function addFiles(files){
  let added=0,skipped=0;
  for(const file of files){
   if(pending.length>=5||file.size>10*1024*1024||file.size===0){skipped++;continue}
   const url=URL.createObjectURL(file);urls.add(url);pending.push({name:file.name,size:file.size,url,preview:/^image\/(jpeg|png|gif|webp|bmp|avif)$/i.test(file.type)});added++;
  }
  renderPending();update();attachStatus.textContent=(added?added+' attachment'+(added===1?'':'s')+' ready. ':'')+(skipped?'Some files were skipped. Up to 5 non-empty files, 10 MB each.':'');
 }
 for(const id of ['haChatCapture','haChatPhoto','haChatFile'])$(id).addEventListener('change',event=>{addFiles([...event.target.files]);event.target.value=''});
 function scrollBottom(){log.scrollTop=log.scrollHeight}
 function addMessage(author,message,attachments=[]){
  const row=document.createElement('div');row.className='ha-chat-row '+(author==='You'?'ha-chat-outgoing':'ha-chat-incoming');
  const bubble=document.createElement('div');bubble.className='ha-chat-bubble';
  const meta=document.createElement('div');meta.className='ha-chat-meta';
  const name=document.createElement('strong');name.textContent=author;
  const time=document.createElement('time');const now=new Date();time.dateTime=now.toISOString();time.textContent=now.toLocaleTimeString([],{hour:'2-digit',minute:'2-digit'});
  const text=document.createElement('p');text.textContent=message;meta.append(name,time);bubble.append(meta);if(message)bubble.append(text);if(attachments.length){const list=document.createElement('div');list.className='ha-chat-sent-files';list.append(...attachments.map(a=>attachmentNode(a,false)));bubble.append(list)}row.append(bubble);log.append(row);scrollBottom();
 }
 function update(){count.textContent=input.value.length+' / 2000';send.disabled=!input.value.trim()&&!pending.length}
 function reply(text){
  const lower=text.toLowerCase();
  if(/\b(hi|hello|hey|hiya)\b/.test(lower))return 'Hello! Welcome to Ha UI. What would you like to explore today?';
  if(/\b(breakpoint|mobile|iphone|desktop|responsive|tablet)\b/.test(lower))return 'The Breakpoints section has device presets and custom viewport sizes. You can also switch between desktop and mobile in Auto Layout.';
  if(/\b(button|component|card|icon|layout|colour|color|shadow)\b/.test(lower))return 'You can explore those components in the design system sidebar, adjust the live playground and copy your design tokens.';
  if(/\b(thanks|thank)\b/.test(lower))return 'You’re welcome! Enjoy exploring Ha UI.';
  return 'Thanks for trying the chat. This is a local demonstration: your message is displayed here, and no live support agent receives it.';
 }
 function submit(){
  const text=input.value.trim();if(!text&&!pending.length)return;
  const attached=pending.splice(0);addMessage('You',text,attached);renderPending();attachStatus.textContent='';input.value='';update();typing.hidden=false;
  const timer=setTimeout(()=>{timers.delete(timer);addMessage('Ha UI demo',attached.length?'Attachment received in this local demo. No files were uploaded or sent to a live agent.':reply(text));typing.hidden=timers.size===0},650);
  timers.add(timer);input.focus({preventScroll:true});
 }
 // Clicking or tapping the padded composer focuses the native, editable textarea.
 // Preserve normal caret placement and leave attachment/menu/send controls alone.
 const inputBox=chat.querySelector('.ha-chat-input-box');
 inputBox.addEventListener('click',event=>{
  if(event.target.closest('textarea,button,input,a,select,label,.ha-chat-pending,.ha-chat-attach-menu'))return;
  if(document.activeElement!==input){
   input.focus({preventScroll:true});
   input.setSelectionRange(input.value.length,input.value.length);
  }
 });
 input.addEventListener('input',update);
 form.addEventListener('submit',event=>{event.preventDefault();submit()});
 input.addEventListener('keydown',event=>{if(event.key==='Enter'&&!event.shiftKey&&!event.isComposing){event.preventDefault();submit()}});
 function reset(){
  for(const timer of timers)clearTimeout(timer);timers.clear();typing.hidden=true;closeMenu();pending.length=0;for(const url of urls)URL.revokeObjectURL(url);urls.clear();renderPending();attachStatus.textContent='';
  log.replaceChildren();const day=document.createElement('div');day.className='ha-chat-day';day.textContent='Today';log.append(day);
  addMessage('Ha UI demo','Hi! Welcome to Ha UI. Type a message below to try the Liquid Glass chat experience.');
  input.value='';update();
 }
 $('haChatReset').addEventListener('click',()=>{reset();input.focus({preventScroll:true})});
 reset();
})();
