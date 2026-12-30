(()=>{
 'use strict';
 const $=id=>document.getElementById(id);
 const signup=$('haSignupForm'),signin=$('haSigninForm'),verifyForm=$('haVerifyForm');
 if(!signup||!signin||!verifyForm)return;
 const config=window.HA_AUTH_CONFIG, email=$('haSignupEmail'),pass=$('haSignupPassword'),verifyStatus=$('haVerifyStatus'),preview=$('haVerificationPreview'),dialog=$('haVerifiedDialog'),signinStatus=$('haSigninStatus'),signout=$('haSignout');
 const projects=[config,...(config.legacy?[config.legacy]:[])], legacy=config.legacy;
 const signinChoice=$('haSigninProject'),verifyChoice=$('haVerifyProject'),codeField=$('haVerifyCode');
 const selected=field=>field.value==='legacy'&&legacy?legacy:config;
 const selectProject=(field,project)=>{field.value=project===legacy?'legacy':'current'};
 function adjustCode(){const old=selected(verifyChoice)===legacy;codeField.pattern=old?'[0-9]{6,8}':'[0-9]{6}';codeField.maxLength=old?8:6;codeField.placeholder=old?'Enter 6–8 digit code':'Enter six-digit code'}
 verifyChoice.addEventListener('change',()=>{codeField.value='';preview.hidden=true;verifyStatus.textContent='';adjustCode()});
 signinChoice.addEventListener('change',()=>{$('haSigninPassword').value='';signinStatus.textContent='';$('haRecoveryStatus').textContent='';$('haSigninLinkStatus').textContent=''});
 adjustCode();
 let busy=false,session=null,sessionProject=null,recoveryToken=null,recoveryProject=null,lastSend=0,lastLoginLink=0,lastRecovery=0;
 const resetForm=$('haResetForm'),recoveryStatus=$('haRecoveryStatus'),resetStatus=$('haResetStatus');
 const storageKey=project=>'ha-ui.auth.session.v1:'+project.url,oauthKey=project=>'ha-ui.auth.oauth.v1:'+project.url,activeKey='ha-ui.auth.active.v1';
 const readStorage=key=>{try{return sessionStorage.getItem(key)}catch{return null}};
 const writeStorage=(key,value)=>{try{if(value===null)sessionStorage.removeItem(key);else sessionStorage.setItem(key,value)}catch{}};
 const forgetSession=project=>{writeStorage(storageKey(project),null);if(sessionProject===project){session=null;sessionProject=null;writeStorage(activeKey,null);signout.hidden=true}};
 function rememberSession(data,project){session={access_token:data.access_token,refresh_token:data.refresh_token||null,expires_at:Number(data.expires_at)||Date.now()/1000+Number(data.expires_in||3600)};sessionProject=project;writeStorage(storageKey(project),JSON.stringify(session));writeStorage(activeKey,project.url)}
 const loginLink=$('haSigninLink'),loginLinkStatus=$('haSigninLinkStatus');
 const controls=[signinChoice,verifyChoice,...document.querySelectorAll('[data-auth-provider]'),loginLink,$('haRecover'),...resetForm.querySelectorAll('button'),...signup.querySelectorAll('button'),...signin.querySelectorAll('button'),...verifyForm.querySelectorAll('button'),$('haSendVerification'),signout];
 function valid(form,status){
  for(const field of form.querySelectorAll('input')){
   if(!field.checkValidity()||!field.value.trim()){field.setAttribute('aria-invalid','true');status.textContent=field.type==='email'?'Enter a valid email address.':field.minLength>=8?'Enter at least 8 characters for the password.':'Complete all required fields.';field.focus();return false}
   field.removeAttribute('aria-invalid');
  }
  return true;
 }
 function validEmail(){if(email.checkValidity()&&email.value.trim())return true;email.setAttribute('aria-invalid','true');verifyStatus.textContent='Enter your email address in the sign-up form first.';email.focus();return false}
 for(const form of [signup,signin,verifyForm,resetForm])form.addEventListener('input',event=>event.target.removeAttribute('aria-invalid'));
 email.addEventListener('input',()=>{preview.hidden=true;verifyStatus.textContent='';$('haVerifyCode').value=''});
 async function api(path,{body,token,method='POST',project=config}={}){
  if(!projects.includes(project)||!project?.url||!project?.key)throw new Error('Authentication configuration is unavailable.');
  let response;try{response=await fetch(project.url+'/auth/v1/'+path,{method,headers:{apikey:project.key,'Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},...(body?{body:JSON.stringify(body)}:{}),credentials:'omit',cache:'no-store',referrerPolicy:'no-referrer'})}catch{throw new Error('Could not reach Supabase. Check your connection and try again.')}
  const data=await response.json().catch(()=>({}));
  if(!response.ok){const err=new Error('Authentication request failed. Please try again.');err.code=data.error_code||data.code||data.error;err.status=response.status;throw err}
  return data;
 }
 function message(err){
  switch(err.code){
   case 'email_address_not_authorized':return 'Supabase email delivery is restricted to authorised team addresses. Ask the site owner to configure email delivery.';
   case 'over_email_send_rate_limit':case 'over_request_rate_limit':return 'Too many requests. Please wait before requesting another email.';
   case 'otp_expired':return 'This code or link is invalid or expired. Request a new email.';
   case 'email_not_confirmed':return 'Your email is not verified yet. Check your inbox or resend the verification email.';
   case 'invalid_credentials':return 'Incorrect email or password. If you registered using an email link, choose Send me a sign-in link instead.';
   case 'otp_disabled':case 'user_not_found':return 'No eligible email account was found. Sign up first or check your email address.';
   case 'weak_password':return 'Choose a stronger password and try again.';
   case 'same_password':return 'Choose a password different from your old one.';
   case 'reauthentication_needed':return 'For security, request a new password recovery email and try again.';
   case 'email_provider_disabled':case 'signup_disabled':return 'Email sign-up is not enabled in the Supabase project.';
   case 'user_already_exists':return 'Account not created. If you already registered, sign in or resend verification.';
   default:return err.status===429?'Too many requests. Please wait and try again.':err.status?'Authentication request failed. Check your details or ask the site owner to review email settings.':err.message;
  }
 }
 async function run(status,action){if(busy)return;busy=true;for(const button of controls)button.disabled=true;try{await action()}catch(err){status.textContent=message(err)}finally{busy=false;for(const button of controls)button.disabled=false}}
 function sent(address){lastSend=Date.now();preview.hidden=false;$('haPreviewRecipient').textContent='Requested for: '+address;verifyStatus.textContent='If your email is eligible, check your inbox for the verification email. Delivery is not guaranteed.'}
 function closeDialog(){if(typeof dialog.close==='function')dialog.close();else dialog.removeAttribute('open')}
 function verified(address,project){selectProject(signinChoice,project);preview.hidden=true;$('haVerifyCode').value='';verifyStatus.textContent='Email verified successfully.';$('haSigninEmail').value=address||'';pass.value='';location.hash='sign-up';if(!dialog.open){if(typeof dialog.showModal==='function')dialog.showModal();else dialog.setAttribute('open','')}}
 async function verifyToken(data,project=config){
  if(!data.access_token)throw new Error('Supabase did not return a verification session.');
  const user=await api('user',{method:'GET',token:data.access_token,project});
  if(!user?.email_confirmed_at)throw new Error('Email verification is not confirmed.');
  // Verification is not sign-in: discard the short-lived session and revoke it remotely.
  await api('logout?scope=local',{token:data.access_token,project}).catch(()=>{});
  verified(user.email,project);
 }
 const redirectSuffix=(project=config)=>'?redirect_to='+encodeURIComponent(project.redirect);
 signup.addEventListener('submit',event=>{event.preventDefault();const status=$('haSignupStatus');if(!valid(signup,status))return;
  const address=email.value.trim(),password=pass.value,fullName=$('haFullName').value.trim();
  run(status,async()=>{status.textContent='Creating account…';selectProject(verifyChoice,config);adjustCode();codeField.value='';const data=await api('signup'+redirectSuffix(),{body:{email:address,password,data:{full_name:fullName}}});pass.value='';
   if(data.access_token){await api('logout?scope=local',{token:data.access_token}).catch(()=>{});status.textContent='Email confirmation appears to be disabled in Supabase. Ask the owner to enable it before relying on verification.';return}
   status.textContent='Sign-up request accepted. Check your email to verify your account.';sent(address);$('haVerifySection').scrollIntoView({block:'start'});
  });
 });
 $('haSendVerification').addEventListener('click',()=>{if(!validEmail())return;
  if(Date.now()-lastSend<60000){verifyStatus.textContent='Please wait at least one minute before resending.';return}
  const address=email.value.trim(),project=selected(verifyChoice);
  run(verifyStatus,async()=>{verifyStatus.textContent='Requesting verification email…';await api('resend'+redirectSuffix(project),{project,body:{email:address,type:'signup'}});sent(address)});
 });
 verifyForm.addEventListener('submit',event=>{event.preventDefault();if(!validEmail()||!valid(verifyForm,verifyStatus))return;
  const address=email.value.trim(),code=codeField.value.trim(),project=selected(verifyChoice);
  if(!(project===legacy?/^\d{6,8}$/:/^\d{6}$/).test(code)){verifyStatus.textContent=project===legacy?'Enter your 6–8 digit legacy code.':'Enter the six-digit verification code.';return}
  run(verifyStatus,async()=>{verifyStatus.textContent='Verifying your code…';await verifyToken(await api('verify',{project,body:{email:address,token:code,type:'email'}}),project)});
 });
 $('haVerifiedClose').addEventListener('click',closeDialog);$('haVerifiedSignin').addEventListener('click',()=>{closeDialog();location.hash='sign-in';$('haSigninEmail').focus({preventScroll:true})});
 async function completeSignIn(data,project=config,restoring=false){
  const token=data.access_token;
  if(!token)throw new Error('Supabase did not return a sign-in session.');
  const user=await api('user',{method:'GET',token,project});
  if(!user?.email_confirmed_at){await api('logout?scope=local',{token,project}).catch(()=>{});throw new Error('Please verify your email first.')}
  if(session&&session.access_token!==token){const old=sessionProject;await api('logout?scope=local',{token:session.access_token,project:old}).catch(()=>{});forgetSession(old)}
  rememberSession(data,project);selectProject(signinChoice,project);signout.hidden=false;signinStatus.textContent='Signed in successfully.';$('haSigninEmail').value=user.email||'';
  if(!restoring)location.hash='sign-in';
 }
 loginLink.addEventListener('click',()=>{
  const field=$('haSigninEmail'),address=field.value.trim();
  if(!field.checkValidity()||!address){field.setAttribute('aria-invalid','true');loginLinkStatus.textContent='Enter your email address first.';field.focus();return}
  if(Date.now()-lastLoginLink<60000){loginLinkStatus.textContent='Please wait one minute before requesting another link.';return}
  const project=selected(signinChoice);
  run(loginLinkStatus,async()=>{loginLinkStatus.textContent='Requesting secure sign-in link…';await api('otp'+redirectSuffix(project),{project,body:{email:address,create_user:false}});lastLoginLink=Date.now();loginLinkStatus.textContent='If your account is eligible, Supabase will email a secure sign-in link. Open it on this device.'});
 });
 signin.addEventListener('submit',event=>{event.preventDefault();if(!valid(signin,signinStatus))return;
  const address=$('haSigninEmail').value.trim(),password=$('haSigninPassword').value,project=selected(signinChoice);
  run(signinStatus,async()=>{signinStatus.textContent='Signing in…';const data=await api('token?grant_type=password',{project,body:{email:address,password}});$('haSigninPassword').value='';
   if(!data.access_token)throw new Error('Supabase did not return a sign-in session.');
   await completeSignIn(data,project);
  });
 });
 async function restoreSession(){
  const preferred=projects.find(p=>p.url===readStorage(activeKey));
  const ordered=preferred?[preferred,...projects.filter(p=>p!==preferred)]:projects;
  const project=ordered.find(p=>readStorage(storageKey(p)));
  if(!project)return;
  let saved;try{saved=JSON.parse(readStorage(storageKey(project))||'null')}catch{forgetSession(project);return}
  if(!saved?.access_token)return;
  run(signinStatus,async()=>{
   try{
    if(Number(saved.expires_at)<=Date.now()/1000+60){
     if(!saved.refresh_token)throw new Error('Your session expired. Sign in again.');
     saved=await api('token?grant_type=refresh_token',{project,body:{refresh_token:saved.refresh_token}});
    }
    await completeSignIn(saved,project,true);
   }catch(err){forgetSession(project);signinStatus.textContent='Your session could not be restored. Please sign in again.'}
  });
 }
 signout.addEventListener('click',()=>run(signinStatus,async()=>{
  const token=session?.access_token,project=sessionProject;
  for(const p of projects)forgetSession(p);
  recoveryToken=null;recoveryProject=null;resetForm.hidden=true;
  if(token){try{await api('logout?scope=local',{token,project})}catch{signinStatus.textContent='Signed out locally. Remote sign-out could not be confirmed.';return}}signinStatus.textContent='Signed out.'
 }));
 $('haRecover').addEventListener('click',()=>{
  const field=$('haSigninEmail'),address=field.value.trim();
  if(!field.checkValidity()||!address){field.setAttribute('aria-invalid','true');recoveryStatus.textContent='Enter your email address first.';field.focus();return}
  if(Date.now()-lastRecovery<60000){recoveryStatus.textContent='Please wait one minute before requesting another email.';return}
  const project=selected(signinChoice);
  run(recoveryStatus,async()=>{recoveryStatus.textContent='Requesting a password recovery link…';await api('recover'+redirectSuffix(project),{project,body:{email:address}});lastRecovery=Date.now();recoveryStatus.textContent='If an eligible account exists, a recovery link will be emailed to you.'});
 });
 async function beginRecovery(token,project=config){
  if(!token)throw new Error('The password reset link is invalid or expired.');
  const user=await api('user',{method:'GET',token,project});
  if(!user?.email_confirmed_at)throw new Error('Please verify your email before resetting your password.');
  for(const p of projects)forgetSession(p);recoveryToken=token;recoveryProject=project;selectProject(signinChoice,project);resetForm.hidden=false;$('haSigninEmail').value=user.email||'';location.hash='sign-in';resetForm.scrollIntoView({block:'start'});$('haNewPassword').focus();resetStatus.textContent='Choose a new password. This recovery session is temporary.';
 }
 resetForm.addEventListener('submit',event=>{
  event.preventDefault();if(!recoveryToken){resetStatus.textContent='Request a new password recovery link.';return}if(!valid(resetForm,resetStatus))return;
  const password=$('haNewPassword').value,confirmation=$('haConfirmPassword').value;
  if(password!==confirmation){resetStatus.textContent='The passwords do not match.';$('haConfirmPassword').focus();return}
  run(resetStatus,async()=>{const project=recoveryProject;await api('user',{method:'PUT',token:recoveryToken,project,body:{password}});const token=recoveryToken;recoveryToken=null;recoveryProject=null;$('haNewPassword').value=$('haConfirmPassword').value='';resetForm.hidden=true;forgetSession(project);await api('logout?scope=local',{token,project}).catch(()=>{});signinStatus.textContent='Password updated successfully. Sign in with your new password.'});
 });
 // Capture the auth response, remove credentials from the address bar, then validate with Supabase.
 const query=new URLSearchParams(location.search),hash=new URLSearchParams(location.hash.slice(1));
 const hasCallback=query.get('auth')==='confirm'||hash.has('access_token')||hash.has('error_description');
 if(hasCallback){
  const token=hash.get('access_token'),tokenHash=query.get('token_hash'),refreshToken=hash.get('refresh_token'),error=hash.get('error_description')||query.get('error_description')||hash.get('error')||query.get('error'),type=hash.get('type')||query.get('type');
  const expiresAt=Number(hash.get('expires_at'))||Date.now()/1000+Number(hash.get('expires_in')||3600);
  // Route a JWT only by its exact configured issuer; Supabase still validates the token.
  function callbackProject(){
   if(!legacy)return config;
   if(token){let issuer;try{const payload=token.split('.')[1].replace(/-/g,'+').replace(/_/g,'/');issuer=JSON.parse(atob(payload)).iss}catch{}
    return projects.find(p=>issuer===p.url+'/auth/v1');
   }
   return projects.find(p=>new URL(p.redirect).origin===location.origin);
  }
  history.replaceState(null,'',location.pathname+'#sign-up');
  run(verifyStatus,async()=>{
   if(error)throw new Error('Email or provider link failed or expired. Request a new link.');
   const project=callbackProject();
   if(!project)throw new Error('Unrecognised authentication project. Request a new link.');
   const oauthPending=readStorage(oauthKey(project));writeStorage(oauthKey(project),null);
   if(type==='invite'||type==='email_change')throw new Error('This email link is not a Ha UI sign-in or signup confirmation link.');
   let data=token?{access_token:token,refresh_token:refreshToken,expires_at:expiresAt}:null;
   if(tokenHash){const verifyType=type==='recovery'?'recovery':type==='magiclink'?'magiclink':'email';data=await api('verify',{project,body:{token_hash:tokenHash,type:verifyType}})}
   if(!data?.access_token){verifyStatus.textContent='Please use the link or code from your email.';return}
   if(type==='recovery'){await beginRecovery(data.access_token,project);return}
   if(type==='magiclink'||(oauthPending&&(!type||type==='signup'))){await completeSignIn(data,project);return}
   await verifyToken(data,project);
  });
 }else restoreSession();
 document.querySelectorAll('[data-auth-provider]').forEach(button=>button.addEventListener('click',()=>{
  const status=button.closest('.account-social').querySelector('.account-provider-status');
  const provider=button.dataset.authProvider.toLowerCase();
  if(!['google','apple'].includes(provider))return;
  run(status,async()=>{
   // Legacy OAuth can automatically create old-project accounts; keep legacy access
   // available through existing passwords or existing-account-only email links.
   if(button.dataset.authPurpose==='signin'&&selected(signinChoice)===legacy&&legacy){status.textContent='For legacy accounts, use your password or request a secure sign-in link.';return}
   const settings=await api('settings',{method:'GET'});
   if(settings.external?.[provider]!==true){status.textContent=button.dataset.authProvider+' sign-in is not configured in Supabase yet.';return}
   writeStorage(oauthKey(config),provider);
   const params=new URLSearchParams({provider,redirect_to:config.redirect});
   location.assign(config.url+'/auth/v1/authorize?'+params.toString());
  });
 }));
})();
