'use strict';
(()=>{
 const root=document.documentElement;
 const key='ha-ui-theme-v1';
 let theme='light';
 try{const saved=localStorage.getItem(key);if(saved==='dark'||saved==='light')theme=saved;}catch{}
 root.dataset.theme=theme;
 function sync(){
  const dark=theme==='dark';
  root.dataset.theme=theme;
  document.querySelector('meta[name="theme-color"]')?.setAttribute('content',dark?'#161633':'#f0efff');
  for(const toggle of document.querySelectorAll('[data-theme-toggle]')){
   toggle.setAttribute('aria-checked',String(dark));
   const icon=toggle.querySelector('.theme-icon');
   if(icon)icon.textContent=dark?'☾':'☀';
  }
  for(const label of document.querySelectorAll('[data-theme-label]'))label.textContent=dark?'Dark':'Light';
 }
 document.addEventListener('DOMContentLoaded',()=>{
  sync();
  for(const toggle of document.querySelectorAll('[data-theme-toggle]'))toggle.addEventListener('click',()=>{
   theme=theme==='dark'?'light':'dark';
   try{localStorage.setItem(key,theme);}catch{}
   sync();
  });
  window.addEventListener('storage',event=>{
   if(event.key===key&&(event.newValue==='light'||event.newValue==='dark')){theme=event.newValue;sync();}
  });
 });
})();
