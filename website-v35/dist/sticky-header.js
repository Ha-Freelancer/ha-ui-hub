(()=>{
 'use strict';
 const header=document.querySelector('.site-header');
 if(!header)return;
 const root=document.documentElement;
 function measure(){
  const height=Math.ceil(header.getBoundingClientRect().height);
  if(height>0 && root.style.getPropertyValue('--ha-header-height')!==height+'px'){
   root.style.setProperty('--ha-header-height',height+'px');
  }
 }
 measure();
 if(typeof ResizeObserver==='function')new ResizeObserver(measure).observe(header);
 window.addEventListener('resize',measure,{passive:true});
 window.addEventListener('orientationchange',measure,{passive:true});
 window.addEventListener('pageshow',measure,{passive:true});
})();
