load(__dir+'/stub.js');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;
function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
const tap=()=>E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));
step(3,0.016);tap();step(3,0.016);
print('before: row on=',E.turborow.dataset.on,'btn show=',E.turbobtn.classList.contains('show'));
E.skinsbtn._fire('click',{stopPropagation(){}});E.code.value='SUPER SWING 99';E.cheat._fire('submit',{preventDefault(){}});
print('after code: turbo',__S.turbo,'unlocked',__S.turboUnlocked,'row on=',E.turborow.dataset.on,'sw=',E.turbo.getAttribute('aria-checked'),'btn=',E.turbobtn.innerHTML,'msg:',E.msg.textContent);
if(!__S.turbo||!__S.turboUnlocked)throw new Error('code did not unlock');
E.turbo._fire('click',{});print('switch click: turbo',__S.turbo,'sw=',E.turbo.getAttribute('aria-checked'),'flash:',E.flash.textContent);if(__S.turbo)throw new Error('switch off failed');
E.turbobtn._fire('click',{});print('corner click: turbo',__S.turbo,'btn=',E.turbobtn.innerHTML);if(!__S.turbo)throw new Error('corner on failed');
print('stored:',localStorage.getItem('hook-hero-turbo'),localStorage.getItem('hook-hero-turbo-unlocked'));
E.close._fire('click',{});tap();let peak=0;for(let k=0;k<240;k++){step(1,0.016);peak=Math.max(peak,Math.hypot(__P.vx,__P.vy));if(__S.state!=='play')break;}
print('peak speed turbo:',peak.toFixed(0));print('TURBO TEST OK');

