const vm=require('node:vm'),fs=require('node:fs'),assert=require('node:assert/strict');
const code=fs.readFileSync(require('node:path').join(__dirname,'../HaUIHub/StudioWeb/verify-email.js'),'utf8');
const callback='https://ha-freelancer.github.io/ha-ui-hub/verify-email.html';
const success='Your email address is confirmed successfully. ✅';
async function run(url, response={ok:true,json:async()=>({id:'fake',email:'test@example.com',email_confirmed_at:'2026-01-01T00:00:00Z'})}) {
 const elements=Object.fromEntries(['verify-form','verify-heading','verify-intro','verify-status','verify-email','verify-send'].map(id=>[id,{textContent:'',hidden:false,disabled:true,value:'test@example.com',reportValidity:()=>true,addEventListener(name,fn){this.submit=fn}}]));
 const requests=[];let scrubbed=false;
 vm.runInNewContext(code,{document:{getElementById:id=>elements[id]},location:new URL(url),URLSearchParams,history:{replaceState(){scrubbed=true}},fetch:async(path,options)=>{requests.push({path,options});return response}});
 await new Promise(r=>setImmediate(r));
 return {elements,requests,scrubbed};
}
(async()=>{
 const s=await run(callback+'#access_token=mock-token&type=magiclink');
 assert.equal(s.elements['verify-status'].textContent,success);assert.equal(s.elements['verify-form'].hidden,true);assert.equal(s.requests[0].options.headers.Authorization,'Bearer mock-token');assert.equal(s.scrubbed,true);
 const n=await run(callback);assert.notEqual(n.elements['verify-status'].textContent,success);assert.equal(n.requests.length,0);
 let submit=n.elements['verify-form'].submit;await submit({preventDefault(){}});assert.equal(n.requests.length,1);assert.equal(n.requests[0].options.method,'POST');assert.equal(JSON.parse(n.requests[0].options.body).email,'test@example.com');assert.notEqual(n.elements['verify-status'].textContent,success);
 const e=await run(callback+'#error=access_denied&error_code=otp_expired');assert.match(e.elements['verify-status'].textContent,/expired/);assert.equal(e.requests.length,0);
 const invalid=await run(callback+'#access_token=fake',{ok:false,status:401});assert.notEqual(invalid.elements['verify-status'].textContent,success);
 const unverified=await run(callback+'#access_token=fake',{ok:true,json:async()=>({id:'fake',email:'test@example.com'})});assert.notEqual(unverified.elements['verify-status'].textContent,success);
 const offline=await run('file:///verify-email.html#access_token=fake');assert.equal(offline.elements['verify-send'].disabled,true);assert.equal(offline.requests.length,0);
 const limited=await run(callback,{ok:false,status:429});await limited.elements['verify-form'].submit({preventDefault(){}});assert.match(limited.elements['verify-status'].textContent,/wait/);assert.equal(limited.elements['verify-send'].disabled,false);
 console.log('PASS: authenticated callback, request, absent token, expired link, forged/invalid token, missing confirmation, offline restriction, rate limit');
})().catch(e=>{console.error(e);process.exitCode=1})
