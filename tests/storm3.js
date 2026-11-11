load(__dir+'/stub.js');localStorage.setItem('hook-hero-storm','1');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);print('no kingdom yet: lock',__KD.lock,'wx',__KD.wx);if(__KD.lock)throw new Error('locked without kingdom');
E.code.value='STORM FOREVER 9';E.cheat._fire('submit',{preventDefault(){}});step(2,0.016);print('msg:',E.msg.textContent,'lock',__KD.lock);if(__KD.lock)throw new Error('lock allowed without kingdom');
E.code.value='CLEAR SKIES 9';E.cheat._fire('submit',{preventDefault(){}});step(2,0.016);print('clear flash:',E.flash.textContent,'map',__S.map);
print('STORM3 TEST OK');
