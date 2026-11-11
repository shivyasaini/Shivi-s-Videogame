load(__dir+'/stub.js');localStorage.setItem('hook-hero-castle','1');localStorage.setItem('hook-hero-storm','1');localStorage.setItem('hook-hero-map','castle');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);print('after reload: lock',__KD.lock,'wx',__KD.wx,'t/KDAY',(__KD.t/300).toFixed(2),'map',__S.map);if(!__KD.lock||__KD.wx!=='rain')throw new Error('lock lost on reload');
E.wrap._listeners.pointerdown.forEach(f=>f({preventDefault(){},target:{}}));step(60,0.05);print('phase after reload',__KD.phase,'light',__KD.light.toFixed(2));if(__KD.phase!=='NIGHT'||__KD.light>0.3)throw new Error('not night after reload');
// a fresh save without the Kingdom must not be locked
print('STORM2 TEST OK');
