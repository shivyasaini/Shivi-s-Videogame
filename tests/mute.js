load(__dir+'/stub.js');localStorage.setItem('hook-hero-music','0');localStorage.setItem('hook-hero-sfx','0');load(__dir+'/check.js');
const E=__els;globalThis.__t=0;function step(n,dt){for(let i=0;i<n;i++){const fs=__rafs();for(const f of fs)f((i+1)*dt*1000+__t);}__t+=n*dt*1000;}
step(3,0.016);print('music on',__M.on,'sfx',__S.sound,'btn',E.music.getAttribute('aria-pressed'));if(__M.on||__S.sound)throw new Error('mute not restored');
E.music._fire('click',{stopPropagation(){}});print('after toggle: music',__M.on,'stored',localStorage.getItem('hook-hero-music'));if(!__M.on||localStorage.getItem('hook-hero-music')!=='1')throw new Error('music toggle not saved');
print('MUTE TEST OK');
